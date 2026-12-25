import BihLaw.Findings.Bih1912

/-!
# BIH-1913 (rejected): files on citizenship in Zapadnohercegovački kanton: classification code 13 (Pravilnik o uredskom poslovanju čl. 24 st. 1) and the example of a subgroup '04-1 – Državljanstvo' (čl. 25 st. 2)

Rejected in MH-1396, like BIH-1912. Pravilnik o sadržaju i načinu obavljanja uredskog poslovanja u Županiji Zapadnohercegovačkoj (Narodne novine Županije
Zapadnohercegovačke 1/21).

* Čl. 24 st. 1, group 13: 'U ovu skupinu spadaju sve vrste predmeta i akata koji se odnose na rođenje, osobna imena, …, državljanstvo, …'.
* Čl. 23 st. 3: a file on matter of two or more codes goes, 'po pravilu, u onu klasifikacijsku oznaku na čiji se sadržaj odnosi pretežni dio materije'.
* Čl. 25 st. 2: 'Podskupine se određuju za predmete i akte koji, u okviru klasifikacijske oznake skupine, čine istu vrstu predmeta i akata, kao na primjer,
  za klasifikacijsku oznaku skupine 04- Unutarnji poslovi – podskupine bi mogle biti: 04-1 – Državljanstvo.'

The same reading as in BIH-1912: a subgroup divides the files of its own group, and a file on citizenship is in group 13. That it is the only example here
does not turn it into a rule on contents.
-/

namespace BihLaw.Findings.Bih1913

open BihLaw BihLaw.Findings.Bih1912

def src (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .bylaw,
    act := "Pravilnik o sadržaju i načinu obavljanja uredskog poslovanja u Županiji Zapadnohercegovačkoj",
    gazette := "Narodne novine Županije Zapadnohercegovačke 1/21", article }

/-- Čl. 24 st. 1: 13 for civil status, 04 for internal affairs. -/
def codes : Codes := ⟨13, 4⟩

/-- **BIH-1913 is no conflict**: no file is both a citizenship file of group 13 and a file within group 04. -/
theorem not_genuine : ¬ GenuineConflict (listed (src "čl. 24 st. 1") codes) (subgroup (src "čl. 25 st. 2") codes) :=
  not_genuine_of _ _ _ (by decide)

/-- Reading not followed: the example lets every file on citizenship be put under 04-1. -/
theorem genuine_if_example_reclassifies :
    GenuineConflict (listed (src "čl. 24 st. 1") codes) (reclassifying (src "čl. 25 st. 2") codes) :=
  genuine_of _ _ _ (by decide) rfl rfl

end BihLaw.Findings.Bih1913
