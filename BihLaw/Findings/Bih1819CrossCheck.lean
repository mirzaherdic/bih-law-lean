import BihLaw.Defeasible

/-!
# BIH-1819, second formalization (MH-1692): how many deputies the chair of the Assembly of the Hercegovačko-neretvanski kanton has

Written without sight of the first module. Texts read in `corpus/`: Ustav Hercegovačko-neretvanskog kantona (2/98, 3/98,
4/00, 7/04, Amendments XIII–XVIII of 2021) čl. 1, 4, 9, 21–53, 85–90; Ustav Federacije Bosne i Hercegovine čl. V.1–V.10,
IV.C.10, IV.C.12, IX.11b, IX.11d; Zakon o Vladi Hercegovačko-neretvanskog kantona (3/07, 5/09) čl. 1–18.

* **Canton**, čl. 30 st. 1: "Skupština Kantona ima predsjednika i zamjenika predsjednika, koji se biraju između poslanika
  Skupštine." St. 2: "Predsjednik i zamjenik predsjednika Skupštine ne mogu biti iz istog konstitutivnog naroda."
* **Federation**, čl. V.7 st. 3: "Svaki klub delegata predlaže jednog kandidata iz reda svojih članova za izbor na mjesto
  predsjedavajućeg ili zamjenika predsjedavajućeg, koje potvrđuje zakonodavni organ kantona." St. 4: "… Ako jedan
  konstitutivni narod nije zastupljen u zakonodavnom organu, jedno od mjesta zamjenika predsjedavajućeg ostaje upražnjeno."
  St. 5: "Tri kandidata koja potvrdi skupština kantona odlučuju između sebe ko će biti predsjedavajući."

The three confirmed candidates of st. 5 fill all the seats: one chairs, so there are two seats of deputy; st. 4 confirms it
('jedno od mjesta zamjenika', one of the seats, stays empty). The canton's article has one.

**'Zamjenika' as one deputy.** The noun is in the singular; st. 2 compares one president with one deputy, and čl. 53 again
names 'predsjednik i zamjenik predsjednika Skupštine', beside 'ministri i njihovi zamjenici' in the plural. The reading 'at
least one deputy' would remove the conflict (`no_collision_if_at_least_one`); nothing in the text supports it. The canton's own later
law speaks of 'zamjenicima predsjedavajućeg' (Zakon o Vladi čl. 7 st. 1), as čl. V.8 st. 2 of the Federation's Constitution
does; a law does not change the canton's Constitution.

**No clause gives way.** Čl. 4 of the canton's Constitution ("ukoliko Ustavom Federacije nije drukčije utvrđeno") is on the
national composition of the bodies, not on their offices; čl. 9 a) is on the protection of rights. The Constitutional
Court's judgment U-48/17 does not name čl. 30.
-/

namespace BihLaw.Findings.Bih1819CrossCheck

/-- The group an assembly member belongs to. Clubs under čl. V.7 st. 2 are those of the three constituent peoples. -/
inductive People where
  | bosniak
  | croat
  | serb
  | other
  deriving DecidableEq

/-- An assembly that forms its leadership. -/
structure Assembly where
  /-- it is the legislative body of a canton of the Federation -/
  cantonal : Bool
  /-- the canton is the Hercegovačko-neretvanski kanton -/
  hnk : Bool
  bosniakDelegates : Nat
  croatDelegates : Nat
  serbDelegates : Nat
  /-- each club has proposed one of its members and the assembly has confirmed the candidates -/
  candidatesConfirmed : Bool

/-- The leadership: the chair, the deputies in office and the seats of deputy left empty. -/
structure Leadership where
  chair : People
  deputies : List People
  vacantDeputySeats : Nat

/-- The seats of deputy, filled or not. -/
def Leadership.deputySeats (l : Leadership) : Nat := l.deputies.length + l.vacantDeputySeats

/-- The officers from the people `p`. -/
def Leadership.from (l : Leadership) (p : People) : Nat := (l.chair :: l.deputies).count p

/-- Čl. V.7 st. 2: a club is formed "uz uslov da postoji najmanje jedan delegat tog konstitutivnog naroda". One club, one
candidate; no club, none. -/
def seatsOfClub (delegates : Nat) : Nat := if 0 < delegates then 1 else 0

def cantonSource (article : String) : Source :=
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .constitution
    act := "Ustav Hercegovačko-neretvanskog kantona"
    gazette := "Službene novine Hercegovačko-neretvanskog kantona 2/98, 3/98, 4/00, 7/04"
    article := article }

def federalSource : Source :=
  { jurisdiction := .fbih, rank := .constitution
    act := "Ustav Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 1/94, 13/97, 16/02, 22/02, 52/02, 60/02, 63/03, 9/04, 20/04, 33/04, 71/05, 72/05, 88/08"
    article := "čl. V.7 st. 3–5" }

/-- Čl. 30 st. 1: "Skupština Kantona ima predsjednika i zamjenika predsjednika, koji se biraju između poslanika Skupštine."

Condition: the assembly of this canton. The article has no exception. That the officers are members of the Assembly is the
same in both constitutions and is not modelled. -/
def onePresidentOneDeputy : Norm Assembly Leadership :=
  { source := cantonSource "čl. 30 st. 1"
    scope := fun s => s.cantonal = true ∧ s.hnk = true
    deontic := .duty fun _ l => l.deputySeats = 1 }

/-- Čl. 30 st. 2: "Predsjednik i zamjenik predsjednika Skupštine ne mogu biti iz istog konstitutivnog naroda." -/
def differentPeoples : Norm Assembly Leadership :=
  { source := cantonSource "čl. 30 st. 2"
    scope := fun s => s.cantonal = true ∧ s.hnk = true
    deontic := .duty fun _ l => ∀ d ∈ l.deputies, d = l.chair → d = .other }

/-- Čl. V.7 st. 3 to 5 (quoted above).

Conditions: the legislative body of any canton; the clubs' candidates are confirmed (st. 3, 4); at most one constituent
people has no member there, the only case st. 4 provides for. Compliance: two seats of deputy; the officers are the candidates
of the clubs, one of each, so nobody outside them. Priority over the canton's constitution: čl. V.4, "Ustavi kantona moraju
biti u skladu sa ovim ustavom." -/
def threeCandidates : Norm Assembly Leadership :=
  { source := federalSource
    scope := fun s => s.cantonal = true ∧ s.candidatesConfirmed = true ∧
      2 ≤ seatsOfClub s.bosniakDelegates + seatsOfClub s.croatDelegates + seatsOfClub s.serbDelegates
    outranks := fun src => ∃ n, src.jurisdiction = .canton n
    deontic := .duty fun s l => l.deputySeats = 2 ∧ l.from .bosniak = seatsOfClub s.bosniakDelegates ∧
      l.from .croat = seatsOfClub s.croatDelegates ∧ l.from .serb = seatsOfClub s.serbDelegates ∧ l.from .other = 0 }

/-- The orders differ, and neither text gives way. -/
theorem unsettled : ¬ Settled onePresidentOneDeputy threeCandidates ∧ ¬ Settled threeCandidates onePresidentOneDeputy :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- Wherever both apply, they collide: one seat of deputy against two. -/
theorem conflict_everywhere (s : Assembly) (ha : onePresidentOneDeputy.scope s) (hb : threeCandidates.scope s) :
    GenuineConflictAt onePresidentOneDeputy threeCandidates s :=
  ⟨⟨Norm.applies_of_no_exceptions rfl ha, Norm.applies_of_no_exceptions rfl hb,
    fun _ hc => absurd (Eq.trans (Eq.symm hc.1) hc.2.1) (by decide)⟩, unsettled⟩

/-- The Assembly of the canton, 30 members (čl. 22): 12 Bosniaks, 12 Croats, 4 Serbs and 2 others. Each club's candidate is
confirmed. -/
def witness : Assembly :=
  { cantonal := true, hnk := true, bosniakDelegates := 12, croatDelegates := 12, serbDelegates := 4
    candidatesConfirmed := true }

/-- **Čl. 30 st. 1 of the canton's Constitution against čl. V.7 st. 3 to 5 of the Federation's.** In the witness the Assembly
is that of the canton (čl. 30) and a canton's legislative body in which all three peoples have a club (čl. V.7). One of the
three confirmed candidates chairs and the other two are deputies; the canton's Constitution has one deputy. -/
theorem conflict : GenuineConflict onePresidentOneDeputy threeCandidates :=
  ⟨witness, conflict_everywhere witness ⟨rfl, rfl⟩ ⟨rfl, rfl, by decide⟩⟩

/-- Where all three peoples are represented the clash does not rest on counting empty seats: a leadership that follows the
Federation's Constitution has an officer of each people, so at least two deputies in office. -/
theorem two_deputies_in_office (l : Leadership)
    (hb : l.from .bosniak = 1) (hc : l.from .croat = 1) (hs : l.from .serb = 1) : 2 ≤ l.deputies.length := by
  obtain ⟨chair, deputies, v⟩ := l
  match deputies with
  | [] => cases chair <;> simp_all [Leadership.from]
  | [d] => cases chair <;> cases d <;> simp_all [Leadership.from]
  | _ :: _ :: _ => simp

/-- The Federation's Constitution is the one to apply (čl. V.4). -/
theorem federation_prevails : Prevails threeCandidates onePresidentOneDeputy witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    ⟨.superior, .inr (.inr ⟨_, rfl⟩), fun h => h⟩, ?_⟩
  have orders : Jurisdiction.canton "Hercegovačko-neretvanski" ≠ .fbih := by decide
  intro β hp
  cases β with
  | specialis => exact orders hp.1
  | posterior => exact orders hp.1
  | superior =>
    rcases hp.1 with ⟨h, _⟩ | ⟨h, _⟩ | h
    · exact orders h
    · cases h
    · exact h
  | express =>
    rcases hp with h | ⟨h, _⟩
    · exact h
    · exact h

/-! ## Controls -/

/-- Čl. 30 st. 2 alone collides with nothing in the witness: the Federation's leadership has officers of three peoples. -/
theorem different_peoples_no_collision : ¬ Collide differentPeoples threeCandidates witness := by
  intro h
  refine h.2.2 ⟨.bosniak, [.croat, .serb], 0⟩ ⟨?_, ?_⟩
  · intro d hd he
    simp at hd
    rcases hd with rfl | rfl <;> cases he
  · decide

/-- With one people unrepresented, the Federation's Constitution leaves one deputy in office and one seat empty. Someone who
counts only the persons in office would see no clash there; the seats still differ (`conflict_everywhere`). -/
theorem one_deputy_in_office_without_serbs :
    ∃ l : Leadership, l.deputies.length = 1 ∧ l.deputySeats = 2 ∧ l.from .bosniak = 1 ∧ l.from .croat = 1 ∧
      l.from .serb = 0 :=
  ⟨⟨.bosniak, [.croat], 1⟩, by decide⟩

/-- The reading not adopted: a president and at least one deputy. -/
def atLeastOneDeputy : Norm Assembly Leadership :=
  { onePresidentOneDeputy with deontic := .duty fun _ l => 1 ≤ l.deputySeats }

/-- On that reading nothing would collide in the witness. -/
theorem no_collision_if_at_least_one : ¬ Collide atLeastOneDeputy threeCandidates witness :=
  fun h => h.2.2 ⟨.bosniak, [.croat, .serb], 0⟩ ⟨by decide, by decide⟩

end BihLaw.Findings.Bih1819CrossCheck
