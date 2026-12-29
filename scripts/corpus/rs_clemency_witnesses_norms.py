#!/usr/bin/env python3
"""Writes norms.jsonl of four RS laws: pardon (31/25), the register of persons convicted of sexual offences against children (28/23),
amnesty (61/18) and witness protection in criminal proceedings (48/03) (MH-2912).

  python3 scripts/corpus/rs_clemency_witnesses_norms.py

The norms are written by hand, after reading each article, in rs_clemency_witnesses_norms/{pardon,register,amnesty,witnesses}.txt, in
the format of rs_confiscation_corruption_norms.py, whose build() writes them; the codes are in WHO. In a list of conditions, '&PAS'
stands for 'the text names no actor (passive)'. Run it again after a rebuild of the text: it overwrites the files.
"""
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import rs_confiscation_corruption_norms as writer  # noqa: E402

ACTS = {"pardon": "zakon-o-pomilovanju",
        "register": "zakon-o-posebnom-registru-lica-pravosnazno-osudjenih-za-krivicna-djela-seksualne-zloupotrebe-i-iskoristavanja-djece",
        "amnesty": "zakon-o-amnestiji", "witnesses": "zakon-o-zastiti-svjedoka-u-krivicnom-postupku"}
WHO = {
    "LAW": "this Law", "CT": "court (sud)", "PR": "prosecutor (tužitelj)", "SP": "suspect (osumnjičeni)", "AC": "accused (optuženi)", "CO": "counsel (branitelj)",
    "PJ": "judge for preliminary proceedings (sudija za prethodni postupak)", "JP": "judge or president of the panel (sudija, odnosno predsjednik vijeća)",
    "PA": "panel (vijeće)", "PA3": "panel of three judges (vijeće sastavljeno od trojice sudija)", "PP": "president of the panel (predsjednik vijeća)",
    "P24": "panel of Article 24 paragraph 5 (vijeće iz člana 24. stav 5.)", "JPA": "judge or panel (sudija, odnosno vijeće)",
    "AP": "person submitting the proposal (podnosilac prijedloga)", "SC": "Supreme Court of the Republic (Vrhovni sud Republike)",
    "PRS": "President of the Republic (predsjednik Republike Srpske)", "MJ": "Ministry of Justice of the Republic (Ministarstvo pravde)",
    "M": "Minister of Justice of the Republic (ministar pravde)", "PC": "Pardon Commission (Komisija za pomilovanje)",
    "PCM": "member of the Pardon Commission (član Komisije)", "PET": "petitioner for pardon (podnosilac molbe)", "CON": "convicted person (osuđeni)",
    "PRI": "prison administration (ustanova za izvršenje sankcija)", "DIR": "prison director (direktor ustanove)",
    "PCB": "prison administration and first-instance court (Ustanova i sud koji je vodio prvostepeni krivični postupak)",
    "KB": "body keeping the Register (nadležna organizaciona jedinica Ministarstva unutrašnjih poslova)",
    "PU": "organisational unit of the Ministry of the Interior of the place of residence (nadležna organizaciona jedinica Ministarstva unutrašnjih poslova)",
}
PASSIVE = "the text names no actor (passive)"
CYRILLIC = str.maketrans("abvgdđežzijklmnoprstćufhcčš", "абвгдђежзијклмнопрстћуфхцчш")
cyrillic_refs = writer.refs_of


def refs_of(text: str, article: str) -> list[str]:
    """The writer reads citations in Cyrillic; the register law is printed in Latin."""
    return cyrillic_refs(text.lower().translate(CYRILLIC), article)


def main() -> int:
    writer.WHO, writer.refs_of = WHO, refs_of
    texts = HERE / "rs_clemency_witnesses_norms"
    return 1 if [p for source, slug in ACTS.items() for p in writer.build(source, slug, texts, {"&PAS": PASSIVE})] else 0


if __name__ == "__main__":
    sys.exit(main())
