import BihLaw.Defeasible

/-!
# BIH-2360, cross-check (MH-2172): the personal number in the central record of citizens

Written from the articles, before the first module was opened.
* Uputstvo 27/00 čl. 3: the Ministry 'upisuje u centralnu evidenciju slijedeće podatke: … jedinstveni matični broj (JMBG)'; čl. 1 st. 2: 'centralne evidencije svih državljana BiH'.
* Zakon o jedinstvenom matičnom broju čl. 18 st. 1: 'Samo ako je to zakonom izričito propisano, JMB se upisuje u … evidenciju o državljanstvu, kao i druge evidencije'.
* The law that prescribes it: Zakon o državljanstvu čl. 35 st. 3 for the records of čl. 35 and 36. The Ministry's record of acquired citizenship (čl. 35 st. 1 tač. a) has three groups:
  international agreement, persons of special benefit, and those naturalised between 6. 4. 1992 and 1. 1. 2006. Citizens by birth and those naturalised later are not in it. No other state law
  in the corpus provides for the number in a central record of citizens. Čl. 20 of the law on the number says from what document it is copied, not where it may be entered.

**What could remove the conflict.**
* Čl. 56 of the law on the number: 'Danom stupanja na snagu ovog zakona prestaju da važe svi zakoni i propisi kojima su se do tada regulisala pitanja vezana za JMB'. Čl. 1 counts
  'upisivanje' and 'korištenje' of the number among the matters of that law. If the clause reaches the last item of čl. 3 of the older Uputstvo, that item ended on 28. 3. 2002 and nothing collides
  (`no_conflict_if_repealed`). If it reaches only the acts on the number itself, the item stands (`conflict`). The words do not say whether a single item of an act on another matter is meant.
* The title of the Uputstvo and the items 'broj rješenja, organ koji je donio rješenje' fit naturalised persons only. Then citizens by birth fall out, and the later naturalised remain
  (`conflict_naturalised_only`), unless the record of files on consent to naturalisation (čl. 36), which also holds the number, is the same record
  (`no_conflict_if_naturalised_only_and_same_record`). Čl. 36 speaks of files, not of citizens.
-/

namespace BihLaw.Findings.Bih2360CrossCheck

inductive Basis where
  | birth
  | naturalisation
  | internationalAgreement
  | specialBenefit
  deriving DecidableEq

/-- A citizen of BiH is entered in the central record kept by the Ministry. -/
structure Entry where
  basis : Basis
  /-- The day citizenship was acquired, `YYYYMMDD`. -/
  acquired : Nat
  /-- The citizen has a personal number. -/
  hasNumber : Bool

/-- What the Ministry does with the number. -/
inductive Conduct where
  | enter
  | leaveOut
  deriving DecidableEq

def instruction : Source :=
  { jurisdiction := .state, rank := .bylaw
    act := "Uputstvo o vođenju centralne evidencije lica koja su stekla državljanstvo BiH putem naturalizacije"
    gazette := "Službeni glasnik BiH 27/00", article := "čl. 3, čl. 1 st. 2" }

def numberLaw (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o jedinstvenom matičnom broju"
    gazette := "Službeni glasnik BiH 32/01, 63/08, 103/11, 87/13, 84/15", article := article }

def citizenshipLaw (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o državljanstvu Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 22/16 (službeni prečišćeni tekst)", article := article }

/-- Čl. 3 with čl. 1 st. 2: for every citizen of BiH who has one, the number is entered. -/
def enterNumber : Norm Entry Conduct :=
  { source := instruction
    enacted := 20001027
    scope := fun s => s.hasNumber = true
    deontic := .duty fun _ c => c = .enter }

/-- Zakon o državljanstvu čl. 35 st. 3 with st. 1 tač. a: the law expressly has the number in these records. -/
def prescribedByLaw : Exception Entry :=
  { source := citizenshipLaw "čl. 35 st. 1, 3"
    holds := fun s => s.basis = .internationalAgreement ∨ s.basis = .specialBenefit ∨
      (s.basis = .naturalisation ∧ 19920406 ≤ s.acquired ∧ s.acquired ≤ 20060101) }

/-- Čl. 18 st. 1: the number goes into a record of citizenship or any other record only where a law expressly says so. -/
def onlyByLaw : Norm Entry Conduct :=
  { source := numberLaw "čl. 18 st. 1"
    enacted := 20020328
    scope := fun s => s.hasNumber = true
    exceptions := [prescribedByLaw]
    deontic := .duty fun _ c => c = .leaveOut }

def witness : Entry := { basis := .naturalisation, acquired := 20150601, hasNumber := true }

def witnessBirth : Entry := { basis := .birth, acquired := 20000101, hasNumber := true }

theorem ban_applies : onlyByLaw.applies witness := by
  refine ⟨rfl, ?_⟩
  intro e he
  cases List.mem_singleton.1 he
  simp [prescribedByLaw, witness]

theorem ban_applies_birth : onlyByLaw.applies witnessBirth := by
  refine ⟨rfl, ?_⟩
  intro e he
  cases List.mem_singleton.1 he
  simp [prescribedByLaw, witnessBirth]

theorem clash (s : Entry) : Deontic.Clash enterNumber.deontic onlyByLaw.deontic s :=
  fun _ h => Conduct.noConfusion (h.1.symm.trans h.2)

theorem unsettled : ¬ Settled enterNumber onlyByLaw ∧ ¬ Settled onlyByLaw enterNumber :=
  unsettled_of_rank_ne (by decide) id id

/-- The witness: a person naturalised on 1. 6. 2015 who has a personal number. Čl. 3 of the Uputstvo enters it in the central record; no law says that it goes there, so čl. 18 keeps it out.
A bylaw against a law: the law is applied, and the collision is a defect of the bylaw. -/
theorem conflict : GenuineConflict enterNumber onlyByLaw :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl rfl, ban_applies, clash _⟩, unsettled⟩

/-- The same for a citizen by birth. -/
theorem conflict_by_birth : GenuineConflict enterNumber onlyByLaw :=
  ⟨witnessBirth, ⟨Norm.applies_of_no_exceptions rfl rfl, ban_applies_birth, clash _⟩, unsettled⟩

/-! ## Controls -/

/-- Čl. 56 of the law on the number, read as ending every older rule on entering it. -/
def repealed : Exception Entry :=
  { source := numberLaw "čl. 56", holds := fun _ => True }

def enterNumberRepealed : Norm Entry Conduct := { enterNumber with exceptions := [repealed] }

theorem no_conflict_if_repealed : ¬ GenuineConflict enterNumberRepealed onlyByLaw :=
  fun ⟨_, h⟩ => not_genuine_of_defeated (Or.inl ⟨repealed, List.mem_singleton.2 rfl, trivial⟩) h

/-- The Uputstvo read by its title: a record of those who did not acquire citizenship by birth. -/
def enterNaturalisedOnly : Norm Entry Conduct :=
  { enterNumber with scope := fun s => s.hasNumber = true ∧ s.basis ≠ .birth }

theorem conflict_naturalised_only : GenuineConflict enterNaturalisedOnly onlyByLaw :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩, ban_applies, clash _⟩, unsettled_of_rank_ne (by decide) id id⟩

/-- Zakon o državljanstvu čl. 35 st. 3 with čl. 36, if the record of files on consent to naturalisation were the central record. -/
def consentRecord : Exception Entry :=
  { source := citizenshipLaw "čl. 35 st. 3, čl. 36", holds := fun s => s.basis = .naturalisation }

def onlyByLawSameRecord : Norm Entry Conduct := { onlyByLaw with exceptions := [prescribedByLaw, consentRecord] }

theorem no_conflict_if_naturalised_only_and_same_record : ¬ GenuineConflict enterNaturalisedOnly onlyByLawSameRecord := by
  intro ⟨⟨b, _, _⟩, ⟨ha, hb, _⟩, _⟩
  have h1 := hb.2 prescribedByLaw (by simp [onlyByLawSameRecord])
  have h2 := hb.2 consentRecord (by simp [onlyByLawSameRecord])
  cases b with
  | birth => exact ha.1.2 rfl
  | naturalisation => exact h2 rfl
  | internationalAgreement => exact h1 (Or.inl rfl)
  | specialBenefit => exact h1 (Or.inr (Or.inl rfl))

end BihLaw.Findings.Bih2360CrossCheck
