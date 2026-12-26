import BihLaw.Defects

/-!
# BIH-2357: a citizen's right to the data of the central record (Uputstvo 27/00 čl. 7 st. 1), which may be given only on the authorisation of the minister and two deputy ministers (čl. 5), where a minister has one deputy

Formalized in MH-1772.

* Uputstvo 27/00 čl. 7 st. 1: 'Državljani BiH imaju pravo da budu obaviješteni da li se podaci koji se odnose na njih drže u centralnoj evidenciji, kao i pravo da
  dobiju te podatke u jasnoj formi.' St. 3 gives them protection where the bodies do not act so: the Ministry has the duty to give the data.
* Uputstvo čl. 5: 'Podaci iz centralne evidencije daju se samo na osnovu ovlaštenja ministra i dva zamjenika ministra.'
* Zakon o ministarstvima čl. 20 st. 3: 'Ministar ima jednog zamjenika ministra …'. Zakon o Vijeću ministara čl. 7 st. 1 says the same: 'Svaki ministar ima jednog
  zamjenika ministra, osim ministra odbrane, koji ima dva zamjenika ministra.' The central record is kept by the Ministry of Civil Affairs, once 'civilnih poslova i
  komunikacija' (Uputstvo čl. 2 st. 1).

**Does the Uputstvo still govern?** No act repeals it expressly. The records rulebook 7/14 regulates 'sadržaj i način vođenja' of records (čl. 1) and has no
word on giving out their data, so it leaves čl. 5 and 7 alone; the rulebook 67/09 čl. 6 relied on the Uputstvo in 2009. The clause of the citizenship law that ends earlier
rules (čl. 46) comes from the laws before the Uputstvo.

**What complying means**: the data are given, on the authorisation čl. 5 asks for, by deputies who hold the office.

**Readings on which the duty can be met, not taken**: that čl. 5 now means the minister and the one deputy there is (`possible_if_all_deputies`): the text has the number
'dva'; that čl. 5 binds only access by others (`possible_if_only_others`): it says 'samo' and names no exception. The law on the protection of personal data
12/25, čl. 17, gives a right of access of its own: as the higher rule it may be applied instead of čl. 5, but it does not make the authorisation of čl. 5 available.
-/

namespace BihLaw.Findings.Bih2357

open BihLaw

structure Request where
  /-- the person is a citizen of BiH -/
  citizen : Bool
  /-- data on the person are in the central record -/
  inRecord : Bool
  /-- the person asks for them -/
  asks : Bool
  deriving DecidableEq, Repr

/-- How the Ministry handles the request. -/
structure Handling where
  dataGiven : Bool
  ministerAuthorises : Bool
  /-- the number of deputy ministers who authorise -/
  deputiesAuthorising : Nat
  deriving DecidableEq, Repr

/-- Zakon o ministarstvima čl. 20 st. 3 (quoted above): the deputies of the Minister of Civil Affairs. -/
def deputiesInOffice : Nat := 1

def instruction (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw,
    act := "Uputstvo o vođenju centralne evidencije lica koja su stekla državljanstvo BiH putem naturalizacije",
    gazette := "Službeni glasnik BiH 27/00", article }

/-- Čl. 7 st. 1 (quoted above) with an authorisation by `needed` deputies. Conditions: a citizen, whose data are in the record, asks for them. Compliant: the data are
given (čl. 7 st. 1), the minister and `needed` deputies authorise it (čl. 5), and no more deputies authorise than there are (law on ministries čl. 20 st. 3). -/
def giveData (needed : Nat) : Norm Request Handling :=
  { source := instruction "čl. 7 st. 1, čl. 5"
    enacted := 20001027
    scope := fun s => s.citizen = true ∧ s.inRecord = true ∧ s.asks = true
    deontic := .duty fun _ c => c.dataGiven = true ∧ c.ministerAuthorises = true ∧ needed ≤ c.deputiesAuthorising ∧ c.deputiesAuthorising ≤ deputiesInOffice }

/-- Witness: a naturalised citizen in the central record asks the Ministry for the data on them. The second deputy whose authorisation čl. 5 asks for does not exist. -/
theorem defect : ImpossibleDuty (giveData 2) := by
  refine ⟨⟨true, true, true⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, ?_⟩
  intro c ⟨_, _, h1, h2⟩
  have : 2 ≤ 1 := Nat.le_trans h1 h2
  omega

/-- Control, a reading not taken: 'dva zamjenika' read as the deputies there are, that is one. -/
theorem possible_if_all_deputies : ¬ ImpossibleDuty (giveData deputiesInOffice) :=
  not_impossibleDuty_of_meetable rfl fun _ _ => ⟨⟨true, true, 1⟩, rfl, rfl, Nat.le_refl _, Nat.le_refl _⟩

/-- Control, a reading not taken: čl. 5 does not bind the giving of data to the citizen they concern. -/
def giveDataFreely : Norm Request Handling :=
  { giveData 2 with source := instruction "čl. 7 st. 1", deontic := .duty fun _ c => c.dataGiven = true }

theorem possible_if_only_others : ¬ ImpossibleDuty giveDataFreely :=
  not_impossibleDuty_of_meetable rfl fun _ _ => ⟨⟨true, false, 0⟩, rfl⟩

end BihLaw.Findings.Bih2357
