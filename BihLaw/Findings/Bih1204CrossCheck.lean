import BihLaw.Defeasible

/-!
# BIH-1204, cross-check (MH-1253)

Second, independent formalization, written from the claim and the articles in `corpus/` before the first module was
opened (`docs/method/cross-check.md`). Acts: Zakon o predškolskom odgoju i obrazovanju u Kantonu Sarajevo (Službene
novine Kantona Sarajevo 26/08, 21/09, 33/21, 31/22), čl. 1–39, 42–45, 47, 49, 51, 54–61, 63–65, 67–72; Okvirni zakon o
predškolskom odgoju i obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 88/07), read whole.

**Claim.** In Kanton Sarajevo an educator may sit and pass the professional examination once an internship of six months
is over; the state framework law has it passed after one year, and before the end of the second, of direct educational
work.

## Readings

* *State čl. 31 st. 1* sets a window with two ends: 'nakon jedne godine, a prije isteka druge godine neposrednog
  odgojno-obrazovnog rada'. The first end is read as binding, as the words are: an examination passed in the seventh
  month is not one passed after a year of work. Read as an upper limit only, 'nakon jedne godine' would say nothing.
* *State čl. 31 st. 2* leaves 'pitanje polaganja stručnih ispita' to a special regulation of the competent authorities.
  It does not say 'unless they provide otherwise': the regulation works out st. 1, so the norm does not yield. The
  cantonal law must be brought into line with the framework law (čl. 51) and its authorities must apply it (čl. 3).
* *Work done before the first employment* (a volunteer under cantonal čl. 34) may count as direct educational work. It is
  a field of the situation, and the year is counted with it.
* *The internship* is work with the children under the first employment (cantonal čl. 38 st. 1 and 2), so its months are
  months of direct educational work.
-/

namespace BihLaw.Findings.Bih1204CrossCheck

def zpoo (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law,
    act := "Zakon o predškolskom odgoju i obrazovanju u Kantonu Sarajevo",
    gazette := "Službene novine Kantona Sarajevo 26/08, 21/09, 33/21, 31/22", article }

def okvirni (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 88/07", article }

/-- Posts in a preschool institution. -/
inductive Posao where
  | odgajatelj
  /-- 'Stručni saradnik': among the cantonal 'druga stručna lica'. -/
  | strucniSaradnik
  /-- 'Saradnik': named by the state law; whether a cantonal 'stručno lice' is not settled by the text. -/
  | saradnik
  | drugi
  deriving DecidableEq, Repr

structure Zaposlenje where
  /-- The employer is a preschool institution, public or private, in Kanton Sarajevo. -/
  predskolskaUstanovaKS : Bool
  posao : Posao
  /-- 'Prvi put zasnivaju radni odnos u predškolskoj ustanovi'. -/
  prviRadniOdnos : Bool
  /-- Length of the internship in months, as the institution's decision fixes it (cantonal čl. 38 st. 2 and 3). -/
  staz : Nat
  /-- The last month of employment by which the decision has the examination passed (cantonal čl. 38 st. 3 and 4). -/
  rokIzRjesenja : Nat
  /-- Months of direct educational work done before this employment. -/
  ranijiRad : Nat

/-- Conduct: the examination is passed when this many full months of the employment have run. -/
abbrev Polozen := Nat

/-- Cantonal čl. 38 st. 1: "Odgajatelji i druga stručna lica koja prvi put zasnivaju radni odnos u predškolskoj ustanovi
imaju status pripravnika." St. 2: "Pripravnički rad u predškolskoj ustanovi traje najmanje šest mjeseci, a najviše jednu
godinu, i po završetku pripravničkog staža pripravnik je obavezan položiti stručni ispit." St. 3: the institution issues
"rješenje o pripravničkom stažu sa rokom polaganja stručnog ispita". Allowed: to pass at any time from the end of the
internship to the date in the decision. -/
def poZavrsetkuStaza : Norm Zaposlenje Polozen :=
  { source := zpoo "čl. 38 st. 2",
    scope := fun s => s.predskolskaUstanovaKS = true ∧ (s.posao = .odgajatelj ∨ s.posao = .strucniSaradnik) ∧
      s.prviRadniOdnos = true ∧ 6 ≤ s.staz ∧ s.staz ≤ 12,
    deontic := .permission fun s m => s.staz ≤ m ∧ m ≤ s.rokIzRjesenja }

/-- State čl. 31 st. 1: "Odgajatelji, stručni saradnici i saradnici koji prvi put zasnivaju radni odnos u predškolskoj
ustanovi, obavezni su nakon jedne godine, a prije isteka druge godine neposrednog odgojno-obrazovnog rada, položiti
stručni ispit." It holds for private institutions too (čl. 53 st. 2) and in the cantons (čl. 3). -/
def nakonJedneGodine : Norm Zaposlenje Polozen :=
  { source := okvirni "čl. 31 st. 1",
    scope := fun s => s.predskolskaUstanovaKS = true ∧
      (s.posao = .odgajatelj ∨ s.posao = .strucniSaradnik ∨ s.posao = .saradnik) ∧ s.prviRadniOdnos = true,
    deontic := .duty fun s m => 12 ≤ s.ranijiRad + m ∧ s.ranijiRad + m < 24 }

/-- An educator in a first job at a kindergarten in Sarajevo, without earlier work with children. The decision sets an
internship of six months and has the examination passed by the end of the eighth. -/
def witness : Zaposlenje :=
  { predskolskaUstanovaKS := true, posao := .odgajatelj, prviRadniOdnos := true, staz := 6, rokIzRjesenja := 8,
    ranijiRad := 0 }

theorem unsettled : ¬ Settled poZavrsetkuStaza nakonJedneGodine ∧ ¬ Settled nakonJedneGodine poZavrsetkuStaza :=
  unsettled_of_order_ne (by simp [poZavrsetkuStaza, nakonJedneGodine, zpoo, okvirni]) (fun h => h) (fun h => h)

/-- In `witness` the educator meets the conditions of both articles, whose words on the persons are the same. The cantonal
law allows the examination in the seventh month; under the state law it may be passed only after twelve. -/
theorem conflict : GenuineConflict poZavrsetkuStaza nakonJedneGodine := by
  refine ⟨witness, ⟨⟨by simp [poZavrsetkuStaza, witness], by simp [poZavrsetkuStaza]⟩,
    ⟨by simp [nakonJedneGodine, witness], by simp [nakonJedneGodine]⟩, 6, ?_, ?_⟩, unsettled⟩
  · simp [witness]
  · simp [witness]

/-- In `witness` no date honours both: any date the decision allows is too early for the state law. -/
theorem nijedan_datum (m : Nat) (h : witness.staz ≤ m ∧ m ≤ witness.rokIzRjesenja) :
    ¬ (12 ≤ witness.ranijiRad + m ∧ witness.ranijiRad + m < 24) := by
  simp [witness] at *
  omega

/-- With an internship of a full year and a date within the second one, whatever the cantonal law allows honours the state
law: the collision comes from the shorter internships. -/
theorem godina_bez_sukoba (s : Zaposlenje) (m : Nat) (hr : s.ranijiRad = 0) (hs : s.staz = 12)
    (hd : s.rokIzRjesenja < 24) (h : s.staz ≤ m ∧ m ≤ s.rokIzRjesenja) :
    12 ≤ s.ranijiRad + m ∧ s.ranijiRad + m < 24 := by
  omega

end BihLaw.Findings.Bih1204CrossCheck
