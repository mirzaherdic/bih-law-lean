import BihLaw.Defeasible

/-!
# BIH-3517: national structure of the police of Bosansko-podrinjski kanton: by the last census (Zakon o policijskim službenicima čl. 4 st. 1; Zakon o unutrašnjim poslovima čl. 4) vs by the 1991 census until Annex 7 is fully implemented (Constitution of the canton čl. 35 tač. f, čl. 3)

Formalized in MH-2428, on the model of BIH-0748, which compares the same two laws with the Constitution of the Federation.

Modelling choices.
* Situation: one people (or the Others), its share of the canton's population in the 1991 census and in the last one (per mille), and the staff whose
  composition is set. Conduct: the target share of that people among that staff.
* **Pairs.** Čl. 35 tač. f speaks of the 'policija', so it is paired with the rule on the police officers (`conflict`). The rule on all employees of the
  Ministry with its Police Administration is paired with čl. 3, on the composition of 'svih organa' of the canton (`conflict_all_employees`).
* 'Odražava nacionalnu strukturu', 'odražava nacionalni sastav' and 'osigurava zastupljenost … u skladu sa popisom' are read alike: the share among
  the staff is the share in the census named. If a margin is allowed that covers the difference, nothing collides (`no_collision_within_margin`).
* 'Posljednjem važećem popisu' is the last census held, as in BIH-0748. Read as the census the Constitution declares applicable, it would be that of 1991
  and the two shares equal (`no_collision_equal_shares`).
* Čl. 35 tač. f also names the structure of the municipalities. The laws are silent on it; only the canton's share is compared.
* Open term: 'do potpune provedbe Aneksa 7. Dejtonskog sporazuma'.
* The census figures are not in corpus/: the witness has illustrative shares, `conflict_of_shares_ne` holds for any people whose two shares differ.
* One legal order, a law against the constitution: not settled (`unsettled_of_rank_ne`), whatever the dates; the Constitution is the norm to apply
  (`constitution_prevails`).
-/

namespace BihLaw.Findings.Bih3517

/-- The staff whose national composition is being set. -/
inductive Staff where
  /-- the police officers of the Police Administration -/
  | policeOfficers
  /-- all employees of the Ministry with its Police Administration -/
  | allEmployees
  deriving Repr, DecidableEq

/-- Setting the composition of the staff, for one people of the canton. -/
structure Staffing where
  staff : Staff
  /-- The people's share of the canton's population in the 1991 census, per mille. -/
  share1991 : Nat
  /-- Its share in the last census, per mille. -/
  shareLast : Nat
  deriving Repr

/-- A provision of the canton's Constitution. -/
def constitutionSource (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .constitution,
    act := "Ustav Bosansko-podrinjskog kantona Goražde",
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 8/98 (prečišćeni tekst), 10/00, 5/03, 8/04",
    article }

/-- Annex 7 not yet fully implemented (čl. 3, čl. 35 tač. f). -/
def annex7Pending : OpenTerm Staffing :=
  { term := "do potpune provedbe Aneksa 7. Dejtonskog sporazuma"
    source := constitutionSource "čl. 35 tač. f"
    decidedBy := "no body named"
    why := "the Constitution does not say who establishes that Annex 7 has been fully implemented" }

/-- Police law čl. 4 st. 1: 'Struktura policijskih službenika u Upravi policije odražava nacionalni sastav stanovništva na teritoriji koju obuhvata Kanton
prema posljednjem važećem popisu stanovništva u Bosni i Hercegovini.' Condition: the police officers of the Police Administration. -/
def lastCensusPolice : Norm Staffing Nat :=
  { source :=
      { jurisdiction := .canton "Bosansko-podrinjski", rank := .law,
        act := "Zakon o policijskim službenicima Bosansko-podrinjskog kantona Goražde",
        gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 13/19, 7/20 – ispravka, 2/21 – ispravka, 11/21",
        article := "čl. 4 st. 1" }
    enacted := 20191113
    scope := fun s => s.staff = .policeOfficers
    deontic := .duty fun s target => target = s.shareLast }

/-- Interior law čl. 4: 'Sastav uposlenih u Ministarstvu i Upravi policije odražava nacionalnu strukturu stanovništva na teritoriji kantona, prema
posljednjem važećem popisu stanovništva u BiH.' Condition: the employees of the Ministry with its Police Administration. -/
def lastCensusAll : Norm Staffing Nat :=
  { source :=
      { jurisdiction := .canton "Bosansko-podrinjski", rank := .law,
        act := "Zakon o unutrašnjim poslovima Bosansko-podrinjskog kantona Goražde",
        gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 6/15",
        article := "čl. 4" }
    enacted := 20150703
    scope := fun s => s.staff = .allEmployees
    deontic := .duty fun s target => target = s.shareLast }

/-- Constitution of the canton čl. 35 tač. f, among the tasks of the Government: 'Osiguranje da nacionalna struktura policije odražava nacionalnu
strukturu stanovništva Kantona i Općina u sastavu Kantona sa popisom stanovništva iz 1991. godine, do potpune provedbe Aneksa 7. Dejtonskog sporazuma.'
Conditions: the police; Annex 7 not fully implemented (open term). -/
def census1991Police : Norm Staffing Nat :=
  { source := constitutionSource "čl. 35 tač. f"
    scope := fun s => s.staff = .policeOfficers ∧ annex7Pending.Holds s
    deontic := .duty fun s target => target = s.share1991 }

/-- Constitution of the canton čl. 3: 'Sastav svih organa u Bosansko-podrinjskom kantonu Goražde i općinama Bosansko-podrinjskog kantona Goražde
osigurava zastupljenost konstitutivnih naroda zajedno sa Ostalim u skladu sa popisom stanovništva iz 1991. godine do potpune provedbe Aneksa 7. Dejtonskog
sporazuma.' Conditions: the staff of a body of the canton, here the Ministry as a whole; Annex 7 not fully implemented (open term). -/
def census1991AllBodies : Norm Staffing Nat :=
  { source := constitutionSource "čl. 3"
    scope := fun s => s.staff = .allEmployees ∧ annex7Pending.Holds s
    deontic := .duty fun s target => target = s.share1991 }

/-- For the police officers the two texts collide for every people whose two shares differ, while Annex 7 is not fully implemented. -/
theorem conflict_of_shares_ne (s : Staffing) (hs : s.staff = .policeOfficers) (hne : s.share1991 ≠ s.shareLast)
    (h : Determined [annex7Pending] s) : GenuineConflictAt lastCensusPolice census1991Police s :=
  ⟨⟨Norm.applies_of_no_exceptions rfl hs,
      Norm.applies_of_no_exceptions rfl ⟨hs, h annex7Pending (List.Mem.head _)⟩,
      fun _ ⟨h1, h2⟩ => hne (h2.symm.trans h1)⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Illustrative shares, not census figures: 300 per mille of the canton's population in 1991, 50 in the last census. -/
def witness : Staffing := { staff := .policeOfficers, share1991 := 300, shareLast := 50 }

/-- The witness in words: the Police Administration fills posts of police officers while Annex 7 is not fully implemented, and the share of one people in
the canton's population differs between the census of 1991 and the last one. The law wants its share among the officers to follow the last census, the
canton's Constitution that of 1991. -/
theorem conflict (h : Determined [annex7Pending] witness) : GenuineConflict lastCensusPolice census1991Police :=
  ⟨witness, conflict_of_shares_ne witness rfl (by decide) h⟩

/-- The same for all employees of the Ministry, between čl. 4 of the interior law and čl. 3 of the Constitution. -/
theorem conflict_all_employees (s : Staffing) (hs : s.staff = .allEmployees) (hne : s.share1991 ≠ s.shareLast)
    (h : Determined [annex7Pending] s) : GenuineConflictAt lastCensusAll census1991AllBodies s :=
  ⟨⟨Norm.applies_of_no_exceptions rfl hs,
      Norm.applies_of_no_exceptions rfl ⟨hs, h annex7Pending (List.Mem.head _)⟩,
      fun _ ⟨h1, h2⟩ => hne (h2.symm.trans h1)⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The Constitution is the norm to apply, though the law is later. -/
theorem constitution_prevails (h : Determined [annex7Pending] witness) : Prevails census1991Police lastCensusPolice witness :=
  (superior_beats_posterior (a := census1991Police) (b := lastCensusPolice) (s := witness) rfl (by decide) (fun h => h) (fun h => h)
    (Norm.applies_of_no_exceptions rfl ⟨rfl, h annex7Pending (List.Mem.head _)⟩) (Norm.applies_of_no_exceptions rfl rfl)).2

/-- Control: a people with the same share in both censuses. -/
theorem no_collision_equal_shares (s : Staffing) (h : s.share1991 = s.shareLast) :
    ¬ Collide lastCensusPolice census1991Police s :=
  fun ⟨_, _, hc⟩ => hc s.shareLast ⟨rfl, h.symm⟩

/-- 'Odražava' read with a margin of `m` per mille either way, in both texts. -/
def withMargin (m : Nat) (share : Staffing → Nat) (n : Norm Staffing Nat) : Norm Staffing Nat :=
  { n with deontic := .duty fun s target => target ≤ share s + m ∧ share s ≤ target + m }

/-- Control: where one margin covers the difference of the shares, one composition honours both. -/
theorem no_collision_within_margin (m : Nat) (s : Staffing) (h1 : s.share1991 ≤ s.shareLast + m) (h2 : s.shareLast ≤ s.share1991 + m) :
    ¬ Collide (withMargin m (·.shareLast) lastCensusPolice) (withMargin m (·.share1991) census1991Police) s :=
  fun ⟨_, _, hc⟩ => hc s.shareLast
    ⟨⟨Nat.le_add_right _ _, Nat.le_add_right _ _⟩, ⟨h2, h1⟩⟩

end BihLaw.Findings.Bih3517
