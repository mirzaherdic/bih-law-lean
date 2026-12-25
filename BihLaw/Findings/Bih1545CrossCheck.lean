import BihLaw.Defeasible

/-!
# BIH-1545, cross-check (MH-1419)

Second formalization, written without reading `BihLaw.Findings.Bih1545` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1419 and the texts in `corpus/`.

**The texts.**
* Agreement čl. 31 st. 1: "Na osnovu izvanrednih i objektivno ocijenjenih radnih rezultata policijskog službenika, policijski komesar
  istom može dodijeliti jednokratni dodatak na platu u iznosu do 30% od osnovne plate." St. 2: "Dodatak … može se isplatiti istom
  policijskom službeniku najviše pet puta godišnje, s tim da se isti ne može isplaćivati kolektivno svim policijskim službenicima,
  osim ukoliko su svi učestvovali u ostvarivanju …" St. 3: to the commissioner the minister may grant it.
* Law of 2006, čl. 88 st. 1: "Na osnovu izvanrednih i objektivno ocijenjenih radnih rezultata policijskog službenika ministar na prijedlog
  policijskog komesara može odlučiti o jednokratnom dodatku na plaću tom službeniku do 30% od osnovne plaće." St. 2: "Dodatak za
  izvanredne radne rezultate može se isplatiti istom policijskom službeniku dva puta godišnje."

**Reading.** Čl. 88 gives a power to a named body and fixes how often it may be used. A public body has only the powers given to it, so the
supplement is lawful only when the minister decides on the commissioner's proposal, and 'dva puta godišnje' is a limit. The two
points are independent: each alone makes the conflict (`conflict` as to who decides, `conflict_frequency` as to the number).

**Why the old law still applies.** Law of 2018, čl. 133 st. 2: "odredbe Poglavlja VI - PRIMANJA POLICIJSKIH SLUŽBENIKA, od člana 84.
do člana 96. … će se nastaviti primjenjivati do donošenja Zakona o platama i naknadama policijskih službenika Kantona Sarajevo".
The corpus records no such pay law; its absence is a condition of the law's norm.

**Priority.**
* Čl. 93 of the law of 2018: collective agreements "primjenjuju se na policijske službenike, ukoliko nije drugačije određeno ovim
  zakonom". The law does not give way to the agreement. Čl. 133 st. 2 is a provision of that law, so what it keeps is determined by it.
* Agreement čl. 3 st. 3: "Ako je neko pravo iz radnog odnosa različito uređeno odredbama važećeg Zakona o radu ili drugim propisima
  koji definišu radnopravne odnose, ovim ili drugim kolektivnim ugovorom, … za uposlenike se primjenjuje najpovoljnije pravo." It makes
  the agreement give way where a regulation gives more. Where the agreement gives more, a clause of the lower act cannot
  set the law aside.
* Zakon o radu FBiH čl. 19 st. 3 (the most favourable right) speaks of a right regulated by 'ovim zakonom, kolektivnim ugovorom,
  pravilnikom o radu ili ugovorom o radu': it names no other law. Čl. 141 st. 1 wants the agreement 'u skladu sa zakonom i drugim
  propisima'.

The favourable-right clause changes nothing here: the law never allows more payments or a higher amount than the agreement.

-/

namespace BihLaw.Findings.Bih1545CrossCheck

open BihLaw

/-- The one who decides on the supplement. -/
inductive Decider where
  | commissioner
  | ministerOnProposal
  | ministerAlone
  deriving DecidableEq, Repr

/-- An officer considered for the one-off supplement. -/
structure Situation where
  /-- a police officer employed in the Uprava policije of Kanton Sarajevo (law of 2018 čl. 2 st. 1 and 2; agreement čl. 1 and 2) -/
  officer : Bool
  /-- the pay is for a time in which the agreement is applied: 1. 1. 2026 to 31. 12. 2027 (čl. 81; at most three months longer, čl. 74 st. 2) -/
  agreementApplied : Bool
  /-- the Zakon o platama i naknadama policijskih službenika Kantona Sarajevo has been adopted (law of 2018 čl. 133 st. 2) -/
  payLawAdopted : Bool
  /-- the officer is the police commissioner (agreement čl. 31 st. 3) -/
  isCommissioner : Bool
  /-- the supplement would be paid to all officers collectively without all having taken part in the results (agreement čl. 31 st. 2) -/
  collectiveWithoutPart : Bool
  /-- how many times the supplement was already paid to the officer in the year -/
  paidThisYear : Nat
  deriving DecidableEq, Repr

/-- The conduct: one more payment of the supplement in the year. -/
structure Grant where
  by_ : Decider
  /-- percent of the basic salary -/
  percent : Nat
  deriving DecidableEq, Repr

/-- The collective agreement of the police of Kanton Sarajevo. The corpus gives it the rank `bylaw`: the schema has none for an
agreement, and Zakon o radu čl. 141 st. 1 wants it 'u skladu sa zakonom i drugim propisima', so it stands below a law. -/
def kuSource (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .bylaw
    act := "Kolektivni ugovor između Vlade Kantona Sarajevo i Sindikata policije Kantona Sarajevo"
    gazette := "Službene novine Kantona Sarajevo 13/26"
    article := article }

/-- The pay chapter (čl. 84–96) of the law of 2006, kept in application by čl. 133 st. 2 of the law of 2018 (38/18). -/
def lawSource (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law
    act := "Zakon o policijskim službenicima Kantona Sarajevo (25/06)"
    gazette := "Službene novine Kantona Sarajevo 25/06, 4/08"
    article := article }

/-- The ground both articles name in the same words; whether results are exceptional is for the authority to assess. -/
def exceptionalResults : OpenTerm Situation :=
  { term := "izvanrednih i objektivno ocijenjenih radnih rezultata"
    source := lawSource "čl. 88 st. 1"
    decidedBy := "policijski komesar (Kolektivni ugovor čl. 31 st. 1), ministar na prijedlog policijskog komesara (Zakon 25/06 čl. 88 st. 1)"
    why := "neither act says which results are exceptional; the authority assesses them in each case" }

/-- Agreement čl. 31 st. 1 and 2. -/
def agreement : Norm Situation Grant where
  source := kuSource "čl. 31 st. 1, 2"
  scope s := s.officer = true ∧ s.agreementApplied = true ∧ s.isCommissioner = false ∧ s.collectiveWithoutPart = false ∧
    exceptionalResults.Holds s
  deontic := .permission fun s g => g.by_ = .commissioner ∧ g.percent ≤ 30 ∧ s.paidThisYear + 1 ≤ 5

/-- Law of 2006 čl. 88 st. 1 and 2: the supplement on this ground is lawful only so. -/
def law : Norm Situation Grant where
  source := lawSource "čl. 88 st. 1, 2"
  scope s := s.officer = true ∧ s.payLawAdopted = false ∧ exceptionalResults.Holds s
  deontic := .duty fun s g => g.by_ = .ministerOnProposal ∧ g.percent ≤ 30 ∧ s.paidThisYear + 1 ≤ 2

/-- An officer, not the commissioner, never yet paid the supplement this year. -/
def first : Situation := ⟨true, true, false, false, false, 0⟩

/-- **If** the authority finds the results exceptional: the commissioner alone grants 30% to an officer who has had no supplement this year. The
agreement allows it; the law leaves the decision to the minister. A law and an act below it are not reconciled by speciality or date. -/
theorem conflict (h : Determined [exceptionalResults] first) : GenuineConflict agreement law := by
  have hr : exceptionalResults.Holds first := h _ (List.mem_singleton.2 rfl)
  refine ⟨first, ⟨⟨⟨rfl, rfl, rfl, rfl, hr⟩, ?_⟩, ⟨⟨rfl, rfl, hr⟩, ?_⟩, ⟨.commissioner, 30⟩, ⟨rfl, by decide, by decide⟩, ?_⟩,
    unsettled_of_rank_ne (by decide) id id⟩
  · intro e he; cases he
  · intro e he; cases he
  · intro hc
    exact absurd hc.1 (by decide)

/-- The same as to the number alone: two payments were made, and the agreement allows a third, which the law allows to nobody. -/
def third : Situation := ⟨true, true, false, false, false, 2⟩

theorem conflict_frequency (h : Determined [exceptionalResults] third) :
    Collide agreement law third ∧ ∀ g : Grant, ¬ (g.by_ = .ministerOnProposal ∧ g.percent ≤ 30 ∧ third.paidThisYear + 1 ≤ 2) := by
  have hr : exceptionalResults.Holds third := h _ (List.mem_singleton.2 rfl)
  have hn : ∀ g : Grant, ¬ (g.by_ = .ministerOnProposal ∧ g.percent ≤ 30 ∧ third.paidThisYear + 1 ≤ 2) :=
    fun _ hg => absurd hg.2.2 (by decide)
  refine ⟨⟨⟨⟨rfl, rfl, rfl, rfl, hr⟩, ?_⟩, ⟨⟨rfl, rfl, hr⟩, ?_⟩, ⟨.commissioner, 30⟩, ⟨rfl, by decide, by decide⟩, hn _⟩, hn⟩
  · intro e he; cases he
  · intro e he; cases he

end BihLaw.Findings.Bih1545CrossCheck
