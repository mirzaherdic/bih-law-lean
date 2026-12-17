#!/usr/bin/env python3
"""Read a public Proton Drive share: list its folders and download its files (MH-159).

The Government of Županija Posavska links its gazette, Narodne novine Županije Posavske, as a Proton Drive
share (`https://drive.proton.me/urls/<token>#<password>`, on www.zupanijaposavska.ba). The share is end-to-end
encrypted: the page is a JavaScript app, but the app's API answers plain HTTPS. This module does what the app
(and Proton's Drive SDK, github.com/ProtonDriveApps/sdk, `internal/sharingPublic`) does:

1. `GET drive/urls/<token>/info` gives the SRP parameters; `POST drive/urls/<token>/auth` with an SRP proof made
   from the URL password (the part after '#') opens a session and returns the share's key, encrypted.
2. The share key's passphrase is decrypted with a key derived from the URL password (bcrypt); each folder's and
   file's key passphrase and name are encrypted to its parent's key (OpenPGP, Curve25519 and AES).
3. Folders are listed by `drive/unauth/v2/volumes/<volume>/folders/<link>/children` and
   `.../links`, files read block by block from the storage URLs of `.../files/<link>/revisions/<revision>`.

The OpenPGP subset Proton uses is decoded here with `cryptography` (X25519, AES) and `bcrypt`; both are system
packages on the runner (python3-cryptography, python3-bcrypt), not vendored, and only this fetcher needs them.
Signatures are not verified: the files are taken as served over HTTPS by the share the official site links.

    python3 scripts/corpus/proton_drive.py 'https://drive.proton.me/urls/H1RAMJGET8#YPeRivbQPWqx' --list [--depth 2]
    python3 scripts/corpus/proton_drive.py URL --get '2026/NN 07-2026.pdf' --out DIR
"""
from __future__ import annotations

import argparse
import base64
import bz2
import hashlib
import json
import secrets
import struct
import sys
import time
import unicodedata
import urllib.error
import urllib.request
import zlib
from pathlib import Path

API = "https://drive.proton.me/api"
HEADERS = {
    "x-pm-appversion": "web-drive@5.0.0",
    "Accept": "application/vnd.protonmail.v1+json",
    "Content-Type": "application/json",
}

# --- OpenPGP (RFC 4880 with RFC 6637 ECDH), the subset Proton Drive uses -------------------------------------------

CURVE25519_OIDS = {bytes.fromhex("2b060104019755010501")}  # cv25519
SYM_KEY_BYTES = {7: 16, 8: 24, 9: 32}  # AES-128, AES-192, AES-256
HASHES = {2: "sha1", 8: "sha256", 9: "sha384", 10: "sha512", 11: "sha224"}


class PGPError(Exception):
    pass


def dearmor(text: str | bytes) -> bytes:
    if isinstance(text, bytes):
        text = text.decode("ascii")
    lines = text.strip().splitlines()
    body, started = [], False
    for line in lines[1:]:
        if line.startswith("-----END"):
            break
        if not started:
            if not line.strip():
                started = True
            continue
        if line.startswith("="):
            continue
        body.append(line.strip())
    return base64.b64decode("".join(body))


def packets(data: bytes):
    """Yield (tag, body) for each packet, partial body lengths joined."""
    i = 0
    while i < len(data):
        head = data[i]
        if not head & 0x80:
            raise PGPError(f"not a packet header at {i}")
        if head & 0x40:  # new format
            tag = head & 0x3F
            i += 1
            body = b""
            while True:
                o = data[i]
                if o < 192:
                    n, i = o, i + 1
                elif o < 224:
                    n, i = ((o - 192) << 8) + data[i + 1] + 192, i + 2
                elif o == 255:
                    n, i = struct.unpack(">I", data[i + 1:i + 5])[0], i + 5
                else:  # partial body length
                    n = 1 << (o & 0x1F)
                    body += data[i + 1:i + 1 + n]
                    i += 1 + n
                    continue
                body += data[i:i + n]
                i += n
                break
        else:
            tag, kind = (head >> 2) & 0x0F, head & 3
            i += 1
            if kind == 3:
                n = len(data) - i
            else:
                size = (1, 2, 4)[kind]
                n = int.from_bytes(data[i:i + size], "big")
                i += size
            body = data[i:i + n]
            i += n
        yield tag, body


def mpi(data: bytes, i: int) -> tuple[bytes, int]:
    bits = struct.unpack(">H", data[i:i + 2])[0]
    n = (bits + 7) // 8
    return data[i + 2:i + 2 + n], i + 2 + n


def s2k_key(spec: bytes, i: int, password: bytes, size: int) -> tuple[bytes, int]:
    kind = spec[i]
    algo = HASHES[spec[i + 1]]
    if kind == 0:
        salt, count, i = b"", 0, i + 2
    elif kind == 1:
        salt, count, i = spec[i + 2:i + 10], 0, i + 10
    elif kind == 3:
        salt, c = spec[i + 2:i + 10], spec[i + 10]
        count, i = (16 + (c & 15)) << ((c >> 4) + 6), i + 11
    else:
        raise PGPError(f"S2K type {kind} not supported")
    key, n = b"", 0
    while len(key) < size:
        h = hashlib.new(algo)
        h.update(b"\0" * n)
        material = salt + password
        if count:
            todo = max(count, len(material))
            whole, rest = divmod(todo, len(material))
            h.update(material * whole + material[:rest])
        else:
            h.update(material)
        key += h.digest()
        n += 1
    return key[:size], i


def cfb_decrypt(key: bytes, iv: bytes, data: bytes) -> bytes:
    from cryptography.hazmat.primitives.ciphers import Cipher, algorithms, modes
    d = Cipher(algorithms.AES(key), modes.CFB(iv)).decryptor()
    return d.update(data) + d.finalize()


class Key:
    """An ECDH Curve25519 (sub)key with its decrypted secret."""

    def __init__(self, keyid: bytes, fingerprint: bytes, oid: bytes, kdf: bytes, secret: bytes):
        self.keyid, self.fingerprint, self.oid, self.kdf, self.secret = keyid, fingerprint, oid, kdf, secret


def unlock(armored: str, passphrase: bytes) -> list[Key]:
    """The decryption subkeys of an armored private key."""
    keys = []
    for tag, body in packets(dearmor(armored)):
        if tag not in (5, 7) or body[0] != 4:
            continue
        algo = body[5]
        if algo != 18:  # only ECDH decrypts
            continue
        i = 6
        oid = body[i + 1:i + 1 + body[i]]
        i += 1 + body[i]
        _, i = mpi(body, i)
        kdf = body[i + 1:i + 1 + body[i]]
        i += 1 + body[i]
        public = body[:i]
        fingerprint = hashlib.sha1(b"\x99" + struct.pack(">H", len(public)) + public).digest()
        usage = body[i]
        if usage == 0:
            plain = body[i + 1:]
        elif usage in (254, 255):
            sym = body[i + 1]
            size = SYM_KEY_BYTES[sym]
            key, j = s2k_key(body, i + 2, passphrase, size)
            iv = body[j:j + 16]
            plain = cfb_decrypt(key, iv, body[j + 16:])
            if usage == 254:
                if hashlib.sha1(plain[:-20]).digest() != plain[-20:]:
                    raise PGPError("bad passphrase (secret key checksum)")
                plain = plain[:-20]
        else:
            raise PGPError(f"S2K usage {usage} not supported")
        secret, _ = mpi(plain, 0)
        if oid not in CURVE25519_OIDS:
            raise PGPError("only Curve25519 ECDH keys are supported")
        keys.append(Key(fingerprint[-8:], fingerprint, oid, kdf, secret.rjust(32, b"\0")))
    if not keys:
        raise PGPError("no ECDH key found")
    return keys


def ecdh_session_key(body: bytes, keys: list[Key]) -> tuple[int, bytes] | None:
    from cryptography.hazmat.primitives.asymmetric.x25519 import X25519PrivateKey, X25519PublicKey
    from cryptography.hazmat.primitives.keywrap import aes_key_unwrap
    if body[0] == 3 and body[9] == 18:  # v3: key id, algorithm
        key = next((k for k in keys if k.keyid == body[1:9]), None)
        i = 10
    elif body[0] == 6 and body[2] == 4 and body[1] == 21 and body[23] == 18:  # v6: v4 fingerprint, algorithm
        key = next((k for k in keys if k.fingerprint == body[3:23]), None)
        i = 24
    else:
        return None
    if key is None:
        return None
    point, i = mpi(body, i)
    wrapped = body[i + 1:i + 1 + body[i]]
    private = X25519PrivateKey.from_private_bytes(key.secret[::-1])
    shared = private.exchange(X25519PublicKey.from_public_bytes(point[1:]))
    param = bytes([len(key.oid)]) + key.oid + bytes([18]) + bytes([len(key.kdf)]) + key.kdf
    param += b"Anonymous Sender    " + key.fingerprint
    hash_algo, sym = HASHES[key.kdf[1]], key.kdf[2]
    kek = hashlib.new(hash_algo, b"\0\0\0\1" + shared + param).digest()[:SYM_KEY_BYTES[sym]]
    m = aes_key_unwrap(kek, wrapped)
    m = m[:-m[-1]]
    if body[0] == 3:
        algo, session, check = m[0], m[1:-2], m[-2:]
    else:  # a v6 PKESK carries no algorithm octet; the SEIPD v2 packet names the cipher
        algo, session, check = None, m[:-2], m[-2:]
    if sum(session) & 0xFFFF != int.from_bytes(check, "big"):
        raise PGPError("session key checksum")
    return algo, session


def seipd2_decrypt(body: bytes, session: bytes) -> bytes:
    """RFC 9580 SEIPD version 2: HKDF-SHA256 message key, chunked AEAD (GCM or OCB)."""
    from cryptography.hazmat.primitives import hashes
    from cryptography.hazmat.primitives.ciphers.aead import AESGCM, AESOCB3
    from cryptography.hazmat.primitives.kdf.hkdf import HKDF
    cipher, mode, chunk_octet = body[1], body[2], body[3]
    salt, data = body[4:36], body[36:]
    if mode == 3:
        aead, nonce_size = AESGCM, 12
    elif mode == 2:
        aead, nonce_size = AESOCB3, 15
    else:
        raise PGPError(f"AEAD mode {mode} not supported")
    size = SYM_KEY_BYTES[cipher]
    info = bytes([0xD2, 2, cipher, mode, chunk_octet])
    derived = HKDF(hashes.SHA256(), size + nonce_size - 8, salt, info).derive(session)
    box, iv = aead(derived[:size]), derived[size:]
    chunk = 1 << (chunk_octet + 6)
    out, index, i = [], 0, 0
    body_end = len(data) - 16
    while i < body_end:
        piece = data[i:min(i + chunk + 16, body_end)]
        out.append(box.decrypt(iv + index.to_bytes(8, "big"), piece, info))
        i += len(piece)
        index += 1
    plain = b"".join(out)
    box.decrypt(iv + index.to_bytes(8, "big"), data[body_end:], info + len(plain).to_bytes(8, "big"))
    return plain


def seipd_decrypt(body: bytes, algo: int | None, session: bytes) -> bytes:
    if body[0] == 2:
        return seipd2_decrypt(body, session)
    if body[0] != 1:
        raise PGPError(f"SEIPD version {body[0]} not supported")
    plain = cfb_decrypt(session, b"\0" * 16, body[1:])
    if plain[14:16] != plain[16:18]:
        raise PGPError("SEIPD quick check failed (wrong session key)")
    if plain[-22:-20] != b"\xd3\x14" or hashlib.sha1(plain[:-20]).digest() != plain[-20:]:
        raise PGPError("SEIPD integrity check (MDC) failed")
    return plain[18:-22]


def literal(data: bytes) -> bytes:
    out = b""
    for tag, body in packets(data):
        if tag == 8:
            algo, rest = body[0], body[1:]
            if algo == 0:
                inner = rest
            elif algo == 1:
                inner = zlib.decompress(rest, -15)
            elif algo == 2:
                inner = zlib.decompress(rest)
            elif algo == 3:
                inner = bz2.decompress(rest)
            else:
                raise PGPError(f"compression {algo}")
            out += literal(inner)
        elif tag == 11:
            n = body[1]
            out += body[2 + n + 4:]
    return out


def decrypt(message: bytes, keys: list[Key] | None = None, password: bytes | None = None,
            session: tuple[int, bytes] | None = None) -> bytes:
    """Decrypt an OpenPGP message (binary) with one of `keys`, a password, or a known session key."""
    found = session
    data = None
    for tag, body in packets(message):
        if tag == 1 and found is None and keys:
            found = ecdh_session_key(body, keys)
        elif tag == 3 and found is None and password is not None:
            if body[0] != 4:
                raise PGPError("SKESK version")
            sym = body[1]
            key, j = s2k_key(body, 2, password, SYM_KEY_BYTES[sym])
            if j != len(body):
                esk = cfb_decrypt(key, b"\0" * 16, body[j:])
                found = esk[0], esk[1:]
            else:
                found = sym, key
        elif tag == 18:
            data = body
    if found is None:
        raise PGPError("no session key for this message")
    if data is None:
        raise PGPError("no encrypted data packet")
    return literal(seipd_decrypt(data, *found))


def content_session_key(key_packet_b64: str, keys: list[Key]) -> tuple[int, bytes]:
    for tag, body in packets(base64.b64decode(key_packet_b64)):
        if tag == 1:
            found = ecdh_session_key(body, keys)
            if found:
                return found
    raise PGPError("content key packet is not for this node key")


# --- SRP (Proton's variant, go-srp) --------------------------------------------------------------------------------

STD = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
BCRYPT = "./ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789"


def bcrypt_b64(raw: bytes) -> str:
    return base64.b64encode(raw).decode().rstrip("=").translate(str.maketrans(STD, BCRYPT))


def expand_hash(data: bytes) -> bytes:
    return b"".join(hashlib.sha512(data + bytes([i])).digest() for i in range(4))


def key_password(password: str, salt_b64: str) -> bytes:
    """Proton's computeKeyPassword: the bcrypt hash of the password, salt and prefix cut off."""
    import bcrypt
    salt = bcrypt_b64(base64.b64decode(salt_b64))[:22]
    return bcrypt.hashpw(password.encode(), b"$2b$10$" + salt.encode())[29:]


def srp_proofs(info: dict, password: str) -> tuple[str, str, bytes]:
    import bcrypt
    signed = info["Modulus"]
    modulus = base64.b64decode(signed.split("\n\n", 1)[1].split("-----BEGIN PGP SIGNATURE-----")[0].strip())
    size = len(modulus)

    def num(b: bytes) -> int:
        return int.from_bytes(b, "little")

    def raw(n: int) -> bytes:
        return n.to_bytes(size, "little")

    big_n, g = num(modulus), 2
    salt = base64.b64decode(info["UrlPasswordSalt"]) + b"proton"
    crypted = bcrypt.hashpw(password.encode(), b"$2b$10$" + bcrypt_b64(salt)[:22].encode())
    x = num(expand_hash(b"$2y$" + crypted[4:] + modulus))
    k = num(expand_hash(raw(g) + modulus)) % big_n
    server = base64.b64decode(info["ServerEphemeral"])
    b = num(server)
    while True:
        a = secrets.randbelow(big_n - 1 - size * 16) + size * 16
        client = pow(g, a, big_n)
        u = num(expand_hash(raw(client) + server))
        if u:
            break
    shared = pow((b - k * pow(g, x, big_n)) % big_n, (u * x + a) % (big_n - 1), big_n)
    proof = expand_hash(raw(client) + server + raw(shared))
    expected = expand_hash(raw(client) + proof + raw(shared))
    return base64.b64encode(raw(client)).decode(), base64.b64encode(proof).decode(), expected


# --- the share -------------------------------------------------------------------------------------------------------


def fetch_block(block: dict, attempts: int = 5) -> bytes:
    request = urllib.request.Request(block["BareURL"], headers={"pm-storage-token": block["Token"]})
    for attempt in range(attempts):
        try:
            with urllib.request.urlopen(request, timeout=300) as response:
                return response.read()
        except (urllib.error.URLError, TimeoutError, ConnectionError):
            if attempt == attempts - 1:
                raise
            time.sleep(5 * (attempt + 1))
    raise RuntimeError("unreachable")


class Share:
    def __init__(self, url: str):
        token_part, _, password = url.partition("#")
        self.token = token_part.rstrip("/").rsplit("/", 1)[1]
        self.password = password
        self.session: dict[str, str] = {}
        self.keys: dict[str, list[Key]] = {}
        self.names: dict[str, str] = {}
        self.login()

    def call(self, path: str, body=None, attempts: int = 4):
        for attempt in range(attempts):
            headers = dict(HEADERS)
            headers.update(self.session)
            data = json.dumps(body).encode() if body is not None else None
            request = urllib.request.Request(API + path, data=data, headers=headers)
            try:
                with urllib.request.urlopen(request, timeout=120) as response:
                    return json.load(response)
            except urllib.error.HTTPError as error:
                if error.code == 401 and self.session and attempt < attempts - 1:
                    self.login()
                    continue
                if error.code in (429, 500, 502, 503) and attempt < attempts - 1:
                    time.sleep(int(error.headers.get("retry-after") or 5))
                    continue
                raise RuntimeError(f"{path}: HTTP {error.code} {error.read()[:300]!r}") from error
            except (urllib.error.URLError, TimeoutError, ConnectionError) as error:
                if attempt == attempts - 1:
                    raise RuntimeError(f"{path}: {error}") from error
                time.sleep(5)
        raise RuntimeError(path)

    def login(self) -> None:
        self.session = {}
        info = self.call(f"/drive/urls/{self.token}/info")
        if info.get("Flags", 0) & 1:
            raise RuntimeError("the share needs a custom password besides the URL's")
        client, proof, expected = srp_proofs(info, self.password)
        auth = self.call(f"/drive/urls/{self.token}/auth",
                         {"ClientEphemeral": client, "ClientProof": proof, "SRPSession": info["SRPSession"]})
        if base64.b64decode(auth["ServerProof"]) != expected:
            raise RuntimeError("SRP server proof does not match")
        self.session = {"x-pm-uid": auth["UID"], "Authorization": "Bearer " + auth["AccessToken"]}
        share = auth["Share"]
        self.volume, self.root = share["VolumeID"], share["LinkID"]
        if "share" not in self.keys:
            passphrase = decrypt(dearmor(share["SharePassphrase"]),
                                 password=key_password(self.password, share["SharePasswordSalt"]))
            self.keys["share"] = unlock(share["ShareKey"], passphrase)

    def links(self, ids: list[str]) -> list[dict]:
        out = []
        for i in range(0, len(ids), 100):
            out += self.call(f"/drive/unauth/v2/volumes/{self.volume}/links", {"LinkIDs": ids[i:i + 100]})["Links"]
        return out

    def child_ids(self, link: str) -> list[str]:
        ids, anchor = [], None
        while True:
            query = f"?AnchorID={anchor}" if anchor else ""
            page = self.call(f"/drive/unauth/v2/volumes/{self.volume}/folders/{link}/children{query}")
            ids += page["LinkIDs"]
            if not page.get("More") or not page.get("AnchorID"):
                return ids
            anchor = page["AnchorID"]

    def node(self, entry: dict, parent_keys: list[Key]) -> dict:
        link = entry["Link"]
        name = decrypt(dearmor(link["Name"]), parent_keys).decode("utf-8")
        passphrase = decrypt(dearmor(link["NodePassphrase"]), parent_keys)
        self.keys[link["LinkID"]] = unlock(link["NodeKey"], passphrase)
        out = {"id": link["LinkID"], "name": name, "folder": link["Type"] == 1,
               "modified": link.get("ModifyTime")}
        if entry.get("File"):
            out["file"] = entry["File"]
        return out

    def root_node(self) -> dict:
        return self.node(self.links([self.root])[0], self.keys["share"])

    def children(self, folder_id: str) -> list[dict]:
        keys = self.keys[folder_id]
        return [self.node(entry, keys) for entry in self.links(self.child_ids(folder_id))]

    def walk(self, depth: int):
        """Yield (path, node) for every node down to `depth` levels below the root."""
        root = self.root_node()

        def go(folder, path, level):
            for child in sorted(self.children(folder["id"]), key=lambda n: n["name"]):
                yield path + [child["name"]], child
                if child["folder"] and level < depth:
                    yield from go(child, path + [child["name"]], level + 1)
        yield from go(root, [], 1)

    def find(self, path: list[str]) -> dict:
        node = self.root_node()
        for part in path:
            # names are compared after NFC normalisation: some folders store them decomposed ('Ž' as 'Z' and a
            # combining caron: '2010-2019/2011/NN ŽP 4-11.pdf', MH-157)
            match = [c for c in self.children(node["id"])
                     if unicodedata.normalize("NFC", c["name"]) == unicodedata.normalize("NFC", part)]
            if not match:
                raise FileNotFoundError("/".join(path))
            node = match[0]
        return node

    def download(self, node: dict) -> bytes:
        file = node["file"]
        session = content_session_key(file["ContentKeyPacket"], self.keys[node["id"]])
        revision = file["ActiveRevision"]["RevisionID"]
        out, index = [], 1
        while True:
            page = self.call(f"/drive/unauth/v2/volumes/{self.volume}/files/{node['id']}/revisions/{revision}"
                             f"?PageSize=50&FromBlockIndex={index}")
            blocks = page["Revision"]["Blocks"]
            if not blocks:
                break
            for block in blocks:
                encrypted = fetch_block(block)
                if hashlib.sha256(encrypted).digest() != base64.b64decode(block["Hash"]):
                    raise PGPError(f"block {block['Index']} hash mismatch")
                out.append(literal(seipd_decrypt(next(b for t, b in packets(encrypted) if t == 18), *session)))
                index = block["Index"] + 1
        return b"".join(out)


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("url", help="the share URL with its '#password'")
    parser.add_argument("--list", action="store_true", help="list folders and files")
    parser.add_argument("--depth", type=int, default=1)
    parser.add_argument("--json", help="write the listing as JSON to this file")
    parser.add_argument("--get", action="append", default=[], help="path of a file in the share (folders joined by /)")
    parser.add_argument("--out", type=Path, default=Path("."))
    args = parser.parse_args()
    share = Share(args.url)
    if args.list:
        listing = []
        for path, node in share.walk(args.depth):
            size = (node.get("file") or {}).get("ActiveRevision", {}).get("Size") or (node.get("file") or {}).get("TotalEncryptedSize")
            print("/".join(path) + ("/" if node["folder"] else f"  {size}"), flush=True)
            listing.append({"path": path, "folder": node["folder"], "size": size, "modified": node["modified"]})
        if args.json:
            Path(args.json).write_text(json.dumps(listing, ensure_ascii=False, indent=1), encoding="utf-8")
    for item in args.get:
        if (args.out / item.rsplit("/", 1)[-1]).exists():
            print(f"{item}: already in {args.out}, skipped")
            continue
        node = share.find(item.split("/"))
        data = share.download(node)
        target = args.out / node["name"]
        target.write_bytes(data)
        print(f"{item}: {len(data)} bytes, sha256 {hashlib.sha256(data).hexdigest()} -> {target}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
