import BihLaw.Defeasible

/-!
# BIH-3038: who prescribes the conditions for servicing fire extinguishers and the exam, FBiH Zakon o zaštiti od požara i vatrogastvu: the ministry of energy (čl. 39 st. 6, čl. 161 tač. 19) or of the interior (čl. 164 tač. 2)

Formalized in MH-2118. Službene novine Federacije BiH 64/09, 77/25 (77/25 replaced only čl. 112 and 114).

**The text.**
* čl. 39 st. 2: extinguishers are maintained and tested by 'pravna lica koja su registrirana i ovlaštena za tu djelatnost'; the work itself is done by 'lica koja su položila stručni ispit iz stava 6. ovog člana i koja imaju
  odobrenje od proizvođača'.
* čl. 39 st. 5: an extinguisher whose vessel must be tested under pressure counts as defective if the test 'nije obavljeno u skladu sa propisom iz stava 6. ovog člana'.
* čl. 39 st. 6: 'Federalno ministarstvo energije, rudarstva i industrije, u saradnji sa Federalnom upravom civilne zaštite, propisat će uslove koje moraju ispunjavati pravna lica koja obavljaju kontrolu ispravnosti, servisiranje
  i održavanje aparata, kao i sadržaj i način polaganja stručnog ispita za lica koja lično (neposredno) obavljaju poslove …'
* čl. 161 tač. 19: that ministry 'donosi: … propis iz člana 39. stav 6. ovog zakona'.
* čl. 164 tač. 2: 'Federalno ministarstvo unutrašnjih poslova donosi: … propis o uslovima koje moraju ispunjavati fizička i pravna lica koja obavljaju kontrolu ispravnosti, servisiranje i održavanje aparata za gašenje početnog
  požara i o sadržaju programa i načinu polaganja stručnog ispita za obavljanje tih poslova'.

**Modelling choices.**
* Situation: one subject the regulation has to settle. Conduct: which of the two ministries prescribes it.
* **Each provision gives the subject to its ministry alone: an inference.** Where the law wants two bodies to take part it says so ('u saradnji sa', čl. 39 st. 6, 159 tač. 1 and 2, 160, 161 tač. 1 and 3), and neither provision
  names the other ministry. If both may prescribe, nothing collides (`no_collision_if_both_may`).
* **Priority.** One act, no clause. Compared whole the conditions cross: čl. 164 also has the conditions for natural persons, and the regulation of čl. 39 st. 6 also the test under pressure (st. 5). Compared by the two shared
  subjects alone they are equal (`conflict_shared_subjects`). Only if st. 5 is not counted does čl. 39 st. 6 become the special rule (`settled_if_pressure_test_left_out`).
-/

namespace BihLaw.Findings.Bih3038

/-- What is to be prescribed. -/
inductive Subject where
  /-- the conditions for legal persons that check, service and maintain extinguishers: čl. 39 st. 6, čl. 164 tač. 2 -/
  | firmConditions
  /-- the content and manner of the exam of those who do the work: čl. 39 st. 6, čl. 164 tač. 2 -/
  | exam
  /-- the conditions for natural persons other than the exam: čl. 164 tač. 2 only -/
  | naturalPersonConditions
  /-- how the vessel is tested under pressure: čl. 39 st. 5 with st. 6 only -/
  | pressureTest
  deriving DecidableEq, Repr

/-- Which ministry has prescribed the subject. -/
structure Prescribed where
  energy : Bool
  interior : Bool
  deriving DecidableEq, Repr

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zaštiti od požara i vatrogastvu", gazette := "Službene novine Federacije BiH 64/09, 77/25", article }

/-- čl. 39 st. 5 and 6, čl. 161 tač. 19 (quoted above). Subjects: the firms' conditions, the exam, the test under pressure. Compliant: the ministry of energy prescribes it, and no other ministry. The cooperation of the Federal
civil protection administration is left out: it does not touch which ministry prescribes. -/
def energyMinistry : Norm Subject Prescribed :=
  { source := src "čl. 39 st. 6, čl. 161 st. 1 tač. 19"
    scope := fun s => s = .firmConditions ∨ s = .exam ∨ s = .pressureTest
    deontic := .duty fun _ c => c.energy = true ∧ c.interior = false }

/-- čl. 164 tač. 2 (quoted above). Subjects: the conditions of legal and of natural persons, the exam. Compliant: the ministry of the interior prescribes it, and no other ministry. -/
def interiorMinistry : Norm Subject Prescribed :=
  { source := src "čl. 164 st. 1 tač. 2"
    scope := fun s => s = .firmConditions ∨ s = .exam ∨ s = .naturalPersonConditions
    deontic := .duty fun _ c => c.interior = true ∧ c.energy = false }

theorem clash (s : Subject) : Deontic.Clash energyMinistry.deontic interiorMinistry.deontic s := by
  rintro ⟨e, i⟩ ⟨⟨h₁, _⟩, _, h₂⟩
  exact Bool.noConfusion (h₁.symm.trans h₂)

/-- The witness in words: the conditions a firm must meet to service extinguishers are to be laid down. Čl. 39 st. 6 and 161 tač. 19 give them to the ministry of energy, čl. 164 tač. 2 to the ministry of the interior. One act, no
clause on priority, conditions that cross: the conflict is genuine. -/
theorem conflict : GenuineConflict energyMinistry interiorMinistry :=
  ⟨.firmConditions, ⟨Norm.applies_of_no_exceptions rfl (Or.inl rfl), Norm.applies_of_no_exceptions rfl (Or.inl rfl), clash _⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := .pressureTest) (Or.inr (Or.inr rfl)) (by rintro (h | h | h) <;> cases h))
      (not_moreSpecific_of (t := .naturalPersonConditions) (Or.inr (Or.inr rfl)) (by rintro (h | h | h) <;> cases h))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- The two subjects both provisions name. -/
def Shared (s : Subject) : Prop := s = .firmConditions ∨ s = .exam

/-- Compared by the shared subjects alone, the conditions are equal and the conflict is as genuine. -/
theorem conflict_shared_subjects :
    GenuineConflict { energyMinistry with scope := Shared } { interiorMinistry with scope := Shared } :=
  ⟨.exam, ⟨Norm.applies_of_no_exceptions rfl (Or.inr rfl), Norm.applies_of_no_exceptions rfl (Or.inr rfl), clash _⟩,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## Controls: the readings not taken -/

/-- If čl. 39 st. 5 adds no subject to the regulation of st. 6, and the natural persons' conditions of čl. 164 are a subject of their own, čl. 39 st. 6 is strictly narrower and prevails: the ministry of energy prescribes for
firms and the exam, the ministry of the interior only the rest. Not taken: st. 5 measures the test under pressure by that very regulation. -/
theorem settled_if_pressure_test_left_out :
    Settled { energyMinistry with scope := Shared } interiorMinistry :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.elim Or.inl (fun h => Or.inr (Or.inl h)), .naturalPersonConditions, Or.inr (Or.inr rfl), by rintro (h | h) <;> cases h⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The two provisions if each only orders its ministry to act and does not shut the other out. -/
def energyMay : Norm Subject Prescribed := { energyMinistry with deontic := .duty fun _ c => c.energy = true }
def interiorMay : Norm Subject Prescribed := { interiorMinistry with deontic := .duty fun _ c => c.interior = true }

/-- Then two regulations, or one issued jointly, honour both. Whether a firm can meet both texts would depend on what they say. -/
theorem no_collision_if_both_may (s : Subject) : ¬ Collide energyMay interiorMay s :=
  fun h => h.2.2 ⟨true, true⟩ ⟨rfl, rfl⟩

end BihLaw.Findings.Bih3038
