import BihLaw.Defeasible

/-!
# BIH-2698 (rejected): psychosomatic damage that showed itself by 23. 12. 1997 (FBiH Zakon o pravima branilaca čl. 9 st. 5 vs čl. 45)

Formalized in MH-3075 from the project's consolidation of 33/04 to 6/26; čl. 45 as 90/17 čl. 11 replaced it, čl. 9 unchanged since 33/04.

Modelling choices.
* **Čl. 45 speaks of every illness**: 'Utvrđivanje da je bolest nastupila ili se pogoršala …, vrši Institut … na osnovu …'. That the papers are early is what it orders, not a condition of its use. Čl. 9 st. 5
  speaks of one kind of damage, of a person who is a war invalid, with a day of its own. It is the narrower rule of the same act and prevails (`settled`).
* **Čl. 45 may not reach the damage at all**: čl. 9 st. 5 counts 'i' damage that is no direct result of the service (medicines, operations, prostheses, the other paired organ), while čl. 45 is on
  illness 'pod okolnostima iz člana 3.'. Then nothing collides (`no_collision_if_beside`).
* **Both may have to be met**: čl. 9 st. 5 says what counts and čl. 45 how it is proved; the law on the control of rights (82/09) čl. 5 st. 3 sends for psychosomatic damage to the manner and the time
  limits of 'čl. 9. i 45.'. Then nothing collides either (`no_collision_if_proof`).
* **The reading not taken**: the missing papers as a condition of a ban. Then the conditions cross and the conflict is genuine (`genuine_if_ban_without_papers`).
-/

namespace BihLaw.Findings.Bih2698

open BihLaw

/-- An illness or disorder that a person puts forward for the percentage of disability. -/
structure Disorder where
  /-- 'kod ratnog vojnog invalida' -/
  ofWarInvalid : Bool
  /-- 'psihosomatskih oštećenja i poremećaja' -/
  psychosomatic : Bool
  /-- 'manifestiralo se do 23.12.1997. godine' -/
  shownByDate : Bool
  /-- 'medicinske dokumentacije o liječenju iz ratnog perioda ili iz perioda od 90 dana od dana otpuštanja iz Oružanih snaga' -/
  earlyPapers : Bool
  deriving Repr

inductive Act where
  | count
  | leaveOut
  deriving DecidableEq, Repr

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o pravima branilaca i članova njihovih porodica"
    gazette := "Službene novine Federacije BiH 33/04, 56/05, 70/07, 9/10, 90/17, 29/22, 60/24, 6/26", article := article }

/-- Čl. 9 st. 5: 'Za određivanje procenta invaliditeta uzimaju se u obzir i oštećenja organizma nastala usljed: … okolnosti pod kojima je kod ratnog vojnog invalida nastupilo oštećenje organizma usljed
psihosomatskih oštećenja i poremećaja i manifestiralo se do 23.12.1997. godine'. -/
def counted : Norm Disorder Act :=
  { source := src "čl. 9 st. 5"
    enacted := 20040620
    scope := fun s => s.ofWarInvalid = true ∧ s.psychosomatic = true ∧ s.shownByDate = true
    deontic := .duty fun _ a => a = .count }

/-- Čl. 45: 'Utvrđivanje da je bolest nastupila ili se pogoršala pod okolnostima iz člana 3. ovog zakona, vrši Institut … na osnovu pregleda i na osnovu medicinske dokumentacije o liječenju iz ratnog perioda
ili iz perioda od 90 dana od dana otpuštanja'. For every illness: counted only on such papers. -/
def proof : Norm Disorder Act :=
  { source := src "čl. 45"
    enacted := 20040620
    scope := fun _ => True
    deontic := .duty fun s a => a = .count → s.earlyPapers = true }

/-- Discharged in April 1996; the disorder first showed itself and was first treated in October 1997. -/
def late : Disorder := { ofWarInvalid := true, psychosomatic := true, shownByDate := true, earlyPapers := false }

/-- Read side by side, the two collide on that disorder. -/
theorem collide : Collide counted proof late :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl trivial, fun _ h => Bool.noConfusion (h.2 h.1)⟩

/-- Čl. 9 st. 5 is the narrower rule and prevails; čl. 45 keeps every other illness. -/
theorem settled : Settled counted proof :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ _ => trivial, { late with psychosomatic := false }, trivial, fun h => Bool.noConfusion h.2.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The rejection. -/
theorem not_genuine : ¬ GenuineConflict counted proof :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inl settled) h

/-! ## Other readings -/

/-- Čl. 45 confined to illness claimed as caused under čl. 3, beside the damage that čl. 9 st. 5 adds. -/
def proofBeside : Norm Disorder Act := { proof with scope := fun s => ¬ counted.scope s }

theorem no_collision_if_beside (s : Disorder) : ¬ Collide counted proofBeside s :=
  fun h => h.2.1.1 h.1.1

/-- Čl. 9 st. 5 as a rule for damage proved as čl. 45 asks (82/09 čl. 5 st. 3: 'na način i u rokovima kako je to propisano čl. 9. i 45.'). -/
def countedIfProved : Norm Disorder Act :=
  { counted with scope := fun s => counted.scope s ∧ s.earlyPapers = true }

theorem no_collision_if_proof (s : Disorder) : ¬ Collide countedIfProved proof s :=
  fun h => h.2.2 .count ⟨rfl, fun _ => h.1.1.2⟩

/-- The reading not taken: čl. 45 as a ban on counting an illness without early papers, with their lack as its condition. -/
def banWithoutPapers : Norm Disorder Act :=
  { proof with
    scope := fun s => s.earlyPapers = false
    deontic := .duty fun _ a => a = .leaveOut }

/-- Then the conditions cross within one act and the conflict is genuine. -/
theorem genuine_if_ban_without_papers : GenuineConflict counted banWithoutPapers :=
  ⟨late,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl rfl,
      fun _ h => Act.noConfusion (h.1.symm.trans h.2)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := { late with earlyPapers := true }) ⟨rfl, rfl, rfl⟩ (fun h => Bool.noConfusion h))
      (not_moreSpecific_of (t := { late with psychosomatic := false }) rfl (fun h => Bool.noConfusion h.2.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Findings.Bih2698
