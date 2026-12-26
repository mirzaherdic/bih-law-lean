import BihLaw.Defeasible

/-!
# BIH-2311 (rejected): admissibility of a vital-interest case started by two chairs of the House of Peoples: two thirds of a club asked for (rules of the Constitutional Court of FBiH čl. 49 st. 1) vs not asked for (Ustav Federacije čl. IV.A.18 st. 1 and 6, Amendment CXVIII)

Formalized in MH-1749. "P": Poslovnik Ustavnog suda Federacije Bosne i Hercegovine (40/10, 18/16; the later decisions 26/23, 37/24 and 98/25 were
not found, see the act's meta.json). "ZPUS": Zakon o postupku pred Ustavnim sudom Federacije Bosne i Hercegovine (6/95, 37/03).

* P čl. 49 st. 1: the Council 'одлучит ће о прихватљивости …, ако су испуњене процесне претпоставке за одлучивање о постојању виталног
  националног интереса конститутивног народа утврђене у члану IV. А. 4. 18а, односно у Амандману XL на Устав, а посебно: да ли је захтјев
  поднијело овлашћено лице, да ли је захтјев подржала двотрећинска већина одговарајућег клуба конститутивног народа, …'
* Amendment XL (čl. IV.A.18a), then in force: only a decision of two thirds of a club led to the Court (item 1 and 4). The two-chair path of
  čl. IV.A.18 ended without it (item 7).
* Amendment CXVIII (79/22, in force 5. 10. 2022), čl. IV.A.18 st. 1: 'U slučaju da dvije trećine jednog od klubova … ili više od jednog predsjedavajućeg
  ili potpredsjedavajućeg Doma naroda odluče …'; st. 6: without agreement in the Joint Commission 'pitanje se prosljeđuje Ustavnom sudu … da donese
  konačnu odluku'; st. 7: the Council decides on admissibility. Amendment CXIX deletes čl. IV.A.18a.

**Why nothing collides.** Čl. 49 st. 1 sets no conditions of its own: they are the procedural conditions 'утврђене у' the Constitution, and the list after
'а посебно' names the chief ones among them. The reference reads on to čl. IV.A.18, which took the place of Amendment XL, as the law's reference to
that amendment does (BIH-2290). There the support of a club is a condition of the first path only. The words fit: 'одговарајућег клуба', the club
concerned, points to a request a club carries, and on the second path there is none (`not_genuine`). This is an inference from the words,
not a priority clause. The reading not taken, the list as fixed conditions of every case, would collide: `genuine_if_list_is_fixed`.
-/

namespace BihLaw.Findings.Bih2311

/-- A case about an act of the Parliament of the Federation, since 5. 10. 2022, before the Council. -/
structure Case where
  /-- Two thirds of a club of a constituent people decided that the act concerns a vital interest. -/
  clubTwoThirds : Bool
  /-- More than one of the chair and deputy chairs of the House of Peoples decided so. -/
  moreThanOneChair : Bool
  /-- The House and the Joint Commission reached no agreement and the question was passed to the Court (st. 5 and 6). -/
  passedToCourt : Bool
  /-- The remaining procedural conditions are met (authorised person, time limits and the like). -/
  otherConditionsMet : Bool
  deriving Repr

/-- Čl. IV.A.18 st. 1: the case was started in one of the two ways. -/
def Case.started (s : Case) : Prop := s.clubTwoThirds = true ∨ s.moreThanOneChair = true

/-- Rules of the Constitutional Court ("P"). -/
def rulesSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Poslovnik Ustavnog suda Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 40/10, 18/16", article := article }

/-- P čl. 49 st. 1, with `club` the condition on the support of a club. The conduct is whether the Council declares the case admissible. Compliant: it does exactly when
the procedural conditions are met. -/
def admissibilityRule (club : Case → Prop) : Norm Case Bool :=
  { source := rulesSource "čl. 49 st. 1"
    enacted := 20100715
    scope := fun _ => True
    deontic := .duty fun s admitted => admitted = true ↔ club s ∧ s.passedToCourt = true ∧ s.otherConditionsMet = true }

/-- The rule as read here: the conditions are those the Constitution lays down, so a club's two thirds are asked for unless the case was started by more
than one chair. -/
def rulesNorm : Norm Case Bool := admissibilityRule Case.started

/-- Amendment CXVIII, čl. IV.A.18 st. 1, 6 and 7 (quoted above). Conditions: a case started in either way and passed to the Court, no other procedural condition missing.
Compliant: the Council admits it, so that the Court gives the final decision. (St. 7 names no grounds; that a case which meets every condition of the
Constitution is to be admitted is the reading most favourable to a conflict.) -/
def constitutionNorm : Norm Case Bool :=
  { source :=
      { jurisdiction := .fbih, rank := .constitution, act := "Odluka kojom se donose amandmani na Ustav Federacije Bosne i Hercegovine",
        gazette := "Službene novine Federacije BiH 79/22 (5. 10. 2022), ispravka 80/22 (7. 10. 2022)", article := "Amandman CXVIII" }
    enacted := 20221005
    scope := fun s => s.started ∧ s.passedToCourt = true ∧ s.otherConditionsMet = true
    deontic := .duty fun _ admitted => admitted = true }

/-- In every case the Constitution's rule governs, admitting it meets both: no genuine conflict. -/
theorem not_genuine : ¬ GenuineConflict rulesNorm constitutionNorm :=
  fun ⟨_, h, _⟩ => h.2.2 true ⟨⟨fun _ => h.2.1.1, fun _ => rfl⟩, rfl⟩

/-- The chair and one deputy chair start the case; no club votes on it; it is passed to the Court. -/
def witness : Case := { clubTwoThirds := false, moreThanOneChair := true, passedToCourt := true, otherConditionsMet := true }

/-- The rule read as a fixed list: two thirds of a club in every case. -/
def fixedListRule : Norm Case Bool := admissibilityRule fun s => s.clubTwoThirds = true

/-- Control, the reading not taken: a fixed list would refuse the case the Constitution sends to the Court. -/
theorem genuine_if_list_is_fixed : GenuineConflict fixedListRule constitutionNorm :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl ⟨Or.inr rfl, rfl, rfl⟩,
      fun _ h => Bool.noConfusion (h.1.1 h.2).1⟩,
    unsettled_of_rank_ne (fun h => Rank.noConfusion h) id id⟩

end BihLaw.Findings.Bih2311
