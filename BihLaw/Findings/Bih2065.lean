import BihLaw.Defeasible

/-!
# BIH-2065 (rejected): who inherits the priority right of use for building (FBiH Zakon o građevinskom zemljištu čl. 27 st. 2 with čl. 23 st. 3, čl. 37 st. 1)

* Čl. 27 st. 2: 'Prvenstveno pravo korištenja zemljišta radi građenja iz prethodnog stava se prenosi i nasljeđuje zajedno sa privremenim pravom
  korištenja zemljišta.' Čl. 23 st. 3: 'Privremeno pravo korištenja zemljišta nasljeđuju zakonski nasljednici ranijeg vlasnika …'
* Čl. 37 st. 1: 'Prvenstveno pravo korištenja zemljišta radi građenja nasljeđuju pod općim uslovima, samo oni zakonski nasljednici koji su
  članovi porodičnog domaćinstva ranijeg vlasnika, odnosno lica iz člana 36. stav 1.'

Formalized in MH-1492.

**Why settled.** Čl. 27 st. 2 governs the priority right only while it goes 'zajedno sa' the temporary right: the right not yet exercised, on land
not yet taken over. Čl. 37 st. 1, as worded, governs the inheritance of the priority right at every stage. For inheritance čl. 27 st. 2 is
therefore strictly narrower, in the same act, and prevails (`settled`, `not_genuine`).

**The act says the same of itself.** Čl. 36 st. 1, which čl. 37 st. 1 refers to, begins 'Ostvareno prvenstveno pravo'. Čl. 17 st. 2 sends to 'čl. 36.
i 37.' the right 'koje je stekao raniji vlasnik zemljišta na osnovu prvenstvenog prava', also for inheritance. Čl. 28 gives the unexercised right
to the 'pravni sljednici ranijeg vlasnika koji nije ostvario prvenstveno pravo', with no word on the household. So čl. 27 and 28 hold before
the right is exercised and čl. 36 and 37 after; read so the two never meet (`apart_if_exercised_only`).

**Transfer left out.** Čl. 27 st. 2 also says 'prenosi'. Transfer between the living is another fact with its own rules (čl. 23 st. 1 and 2, čl. 36), on which čl. 37
says nothing; it is compared apart, as `docs/method/conflicts.md` compares alternatives (MH-1247). Compared whole, the conditions would cross
(`conflict_if_whole`); a rule on transfer gives no reason to apply čl. 37 to the inheritance.
-/

namespace BihLaw.Findings.Bih2065

/-- How the person stands to the former owner. -/
inductive Kin where
  | spouse
  /-- 'potomci, usvojenici i njihovi potomci, roditelji i usvojitelji' (čl. 37 st. 2) -/
  | descendantOrParent
  /-- any other legal heir, such as a brother -/
  | other
  deriving DecidableEq, Repr

/-- A person who would acquire a former owner's priority right. -/
structure Case where
  /-- on death, by law; else by a transaction between the living -/
  inheritance : Bool
  /-- 'zakonski nasljednik' -/
  legalHeir : Bool
  kin : Kin
  /-- 'član porodičnog domaćinstva' -/
  household : Bool
  /-- 'ostvareno' (čl. 36): the priority right was exercised -/
  exercised : Bool
  /-- the former owner still held the temporary right of use -/
  temporaryHeld : Bool
  deriving Repr

/-- Whether the person acquires the priority right. -/
inductive Outcome where
  | acquires
  | not
  deriving DecidableEq, Repr

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o građevinskom zemljištu Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 67/05, 94/18 (presuda Ustavnog suda FBiH)", article }

/-- Čl. 27 st. 2 with čl. 23 st. 3 (quoted above), the limb 'nasljeđuje'. Conditions: inheritance by a legal heir; the temporary right still held;
the priority right not yet exercised. -/
def withTemporary : Norm Case Outcome :=
  { source := src "čl. 27 st. 2"
    scope := fun s => s.inheritance = true ∧ s.legalHeir = true ∧ s.temporaryHeld = true ∧ s.exercised = false
    deontic := .permission fun _ o => o = .acquires }

/-- Čl. 37 st. 2: "Potomci, usvojenici i njihovi potomci, roditelji i usvojitelji nasljeđuju … i kad nisu članovi porodičnog domaćinstva." -/
def closeKin : Exception Case :=
  { source := src "čl. 37 st. 2"
    holds := fun s => s.kin = .descendantOrParent }

/-- Čl. 37 st. 1 (quoted above), as worded: any priority right, exercised or not. 'Lica iz člana 36. stav 1.' are the spouse and the close kin. -/
def householdOnly : Norm Case Outcome :=
  { source := src "čl. 37 st. 1"
    scope := fun s => s.inheritance = true ∧ s.legalHeir = true
    exceptions := [closeKin]
    deontic := .duty fun s o => o = .acquires → s.household = true ∨ s.kin = .spouse ∨ s.kin = .descendantOrParent }

/-- A brother who lived elsewhere, only heir of a former owner who still held the temporary right. -/
def brother : Case := ⟨true, true, .other, false, false, true⟩

theorem notDefeated : ∀ e ∈ [closeKin], ¬ e.holds brother := by
  intro e he hh
  rw [List.mem_singleton.mp he] at hh
  exact Kin.noConfusion hh

theorem clash : Deontic.Clash withTemporary.deontic householdOnly.deontic brother :=
  ⟨.acquires, rfl, fun h => by
    rcases h rfl with h | h | h
    · exact Bool.noConfusion h
    · exact Kin.noConfusion h
    · exact Kin.noConfusion h⟩

/-- As worded the two do say opposite things of the brother. -/
theorem collide : Collide withTemporary householdOnly brother :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩, ⟨⟨rfl, rfl⟩, notDefeated⟩, clash⟩

theorem settled : Settled withTemporary householdOnly :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨h.1, h.2.1⟩, ⟨true, true, .other, false, true, false⟩, ⟨rfl, rfl⟩, fun h => Bool.noConfusion h.2.2.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- **BIH-2065 is no genuine conflict.** -/
theorem not_genuine : ¬ GenuineConflict withTemporary householdOnly :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inl settled) h

/-- Čl. 37 read with čl. 17 st. 2 and čl. 36: the exercised right only. -/
def exercisedOnly : Norm Case Outcome :=
  { householdOnly with scope := fun s => s.inheritance = true ∧ s.legalHeir = true ∧ s.exercised = true }

theorem apart_if_exercised_only (s : Case) : ¬ Collide withTemporary exercisedOnly s :=
  fun h => Bool.noConfusion (h.1.1.2.2.2.symm.trans h.2.1.1.2.2)

/-- Čl. 27 st. 2 compared whole, transfer to the persons of čl. 23 st. 1 included. -/
def withTemporaryWhole : Norm Case Outcome :=
  { withTemporary with
    scope := fun s => ((s.inheritance = true ∧ s.legalHeir = true) ∨ (s.inheritance = false ∧ s.kin ≠ .other)) ∧
      s.temporaryHeld = true ∧ s.exercised = false }

theorem conflict_if_whole : GenuineConflict withTemporaryWhole householdOnly :=
  ⟨brother, ⟨Norm.applies_of_no_exceptions rfl ⟨Or.inl ⟨rfl, rfl⟩, rfl, rfl⟩, ⟨⟨rfl, rfl⟩, notDefeated⟩, clash⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := ⟨false, false, .spouse, true, false, true⟩)
        ⟨Or.inr ⟨rfl, by decide⟩, rfl, rfl⟩ (fun h => Bool.noConfusion h.1))
      (not_moreSpecific_of (t := ⟨true, true, .other, false, true, false⟩) ⟨rfl, rfl⟩ (fun h => Bool.noConfusion h.2.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Findings.Bih2065
