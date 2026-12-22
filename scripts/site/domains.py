"""The legal domain of an act, from its title (MH-656, the findings website).

findings.json records no domain, so the site derives one per norm from the act's title: the title is folded
(Cyrillic to Latin, diacritics dropped, lower case) and the first matching rule of DOMAINS wins. A finding
belongs to every domain of its norms. An act no rule matches falls to OTHER; scripts/site/test_site.py fails
then, so add a rule (or a keyword) here when a new kind of act enters findings.json.
"""
import re
import unicodedata

OTHER = "Other"

# Serbian Cyrillic to Bosnian Latin, then the Latin letters NFD cannot split
_CYR = dict(zip("абвгдђежзијклљмнњопрстћуфхцчџшАБВГДЂЕЖЗИЈКЛЉМНЊОПРСТЋУФХЦЧЏШ",
                ["a", "b", "v", "g", "d", "dj", "e", "z", "z", "i", "j", "k", "l", "lj", "m", "n", "nj", "o", "p",
                 "r", "s", "t", "c", "u", "f", "h", "c", "c", "dz", "s"] * 2))
_LAT = {"đ": "dj", "Đ": "dj"}


def fold(text: str) -> str:
    """Lower-case Latin without diacritics: 'Закон о раду' and 'Zakon o radu' both give 'zakon o radu'."""
    text = "".join(_CYR.get(ch, _LAT.get(ch, ch)) for ch in text)
    text = unicodedata.normalize("NFD", text)
    return "".join(ch for ch in text if not unicodedata.combining(ch)).lower()


# (domain, patterns on the folded title); order matters: the first domain with a matching pattern wins
DOMAINS = [
    ("Constitutional law and elections", [r"\bustav", r"\bstatut brcko", r"izborni zakon", r"smrtne kazne"]),
    ("Personal data", [r"licnih podataka", r"osobnih podataka"]),
    ("Misdemeanours", [r"prekrsaj"]),
    ("Criminal law and procedure", [r"krivicn", r"kazneno", r"kaznenom"]),
    ("Pensions and social security", [r"penzij", r"mirovinsk", r"staz osiguranja", r"profesionalnih bolesti",
                                      r"socijalnom osiguranju"]),
    ("Education", [r"obrazovanj", r"obrazovnih isprava", r"obrazovnih kvalifikacij", r"vaspitanj", r"odgoj", r"skol", r"univerzitet", r"akreditacij", r"ucenik",
                   r"maturs", r"zvanja", r"pedagos", r"studij", r"istrazivack"]),
    ("Health care and health insurance", [r"zdravstv", r"lijek", r"apotek", r"ljekarn", r"medicinsk", r"bolnic",
                                          r"participacij", r"sprijecenosti za rad", r"osiguranog lica"]),
    ("Banking and anti-money laundering", [r"\bban(k|c|ak)", r"pranja novca", r"kreditn", r"izlozenost"]),
    ("Taxes", [r"porez", r"doprinos", r"akciz", r"dodatu vrijednost", r"indirektn", r"amortizacij", r"transfern",
               r"javnih prihoda"]),
    ("Public procurement and concessions", [r"javn\w* nabav", r"e-aukcij", r"direktnog sporazuma",
                                            r"ozbiljnost ponude", r"tendersk", r"koncesi"]),
    ("Inheritance", [r"nasljed", r"testamen", r"ostavinsk"]),
    ("Spatial planning and construction", [r"prostorn", r"uredjenju prostora", r"gradjenj", r"\bgradnj", r"gradjevinar",
                                            r"legalizacij"]),
    ("Property, land registers and cadastre", [r"stvarn\w* prav", r"vlasnistv", r"zemljisn", r"zemljist",
                                               r"katast", r"premjer", r"nepokretnost"]),
    ("Company law and accounting", [r"privredn\w* drustv", r"gospodarsk\w* drustv", r"racunovodstv",
                                     r"revizij", r"registracij\w* poslovnih subjekata", r"\bobrtu\b"]),
    ("Labour", [r"\bradu\b", r"radn\w* odnos", r"radnoj knjizic", r"prisustvu radnika", r"kolektivn",
                r"porodiljsk", r"premjestaj", r"zaposlenik", r"zaposljavanj", r"\bplacama\b"]),
    ("Police and internal affairs", [r"unutrasnj\w* poslov", r"unutarnj\w* poslov", r"policij"]),
    ("Administrative procedure", [r"upravn\w* postup"]),
    ("Civil and non-contentious procedure", [r"parnic", r"izvrsn\w* postup"]),
    ("Public administration, citizenship and asylum", [r"organa uprave", r"ministarstv", r"inspekcij",
                                                       r"imenovanj", r"drzavn\w* sluzb", r"drzavljanstv", r"\bazil"]),
    ("Forests", [r"\bsum(am)?a\b", r"\bsumsk", r"\bsumarstv"]),
    ("Sport", [r"\bsport"]),
    ("Games of chance", [r"\bigr\w* na srec"]),
    ("Road traffic", [r"\bsaobracaj", r"\bpromet\w* na cest"]),
]
_COMPILED = [(name, [re.compile(p) for p in pats]) for name, pats in DOMAINS]
ORDER = [name for name, _ in DOMAINS] + [OTHER]


def domain_of(act_title: str) -> str:
    folded = fold(act_title)
    for name, pats in _COMPILED:
        if any(p.search(folded) for p in pats):
            return name
    return OTHER
