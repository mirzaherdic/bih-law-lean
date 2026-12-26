import BihLaw.Findings.Bih1792

/-!
# BIH-2667: the assembly must dismiss a member of the independent board for the police commissioner who is convicted of a criminal offence (K10 Zakon o unutarnjim poslovima čl. 33 st. 1 tač. a, čl. 29 tač. g) vs no legal consequence can follow a fine or a suspended sentence (FBiH Krivični zakon čl. 117 st. 2, čl. 118 st. 1 tač. a)

Formalized in MH-1936. The sanctions and the deletion of a conviction are those of BIH-1792 (`BihLaw/Findings/Bih1792.lean`); the shape (a duty against a
duty) is that of BIH-2216. This module also holds what BIH-2668 to BIH-2673 share: the member, the measure, the federal norm, the shape of the cantonal duty,
the general theorems, the common questions and the readings not taken.

**The federal law** ("KZ"): Krivični zakon Federacije Bosne i Hercegovine, 36/03 with its amendments to 58/25 (applied in `corpus/`), in force 1. 8. 2003.
* čl. 117 st. 2: 'Pravne posljedice osude ne mogu nastupiti kad je za krivično djelo učinitelju izrečena novčana kazna, sudska opomena ili uvjetna osuda ili
  kad je učinitelj oslobođen kazne.' St. 3: 'Pravne posljedice osude mogu se propisati samo zakonom i nastupaju po sili zakona kojim su propisane.'
* čl. 118 st. 1: 'Pravne posljedice osude koje se odnose na prestanak ili gubitak određenih prava jesu: a) prestanak vršenja određenih poslova ili funkcija u
  organima vlasti, trgovačkim društvima ili u drugim pravnim osobama; … c) oduzimanje dozvola ili odobrenja …'
* čl. 14 st. 2: the general part applies to children over 14 and younger adults 'osim ako posebnim zakonom nije drukčije propisano'.

**The cantonal law.** Zakon o unutarnjim poslovima Kantona 10, Narodne novine Hercegbosanske županije 11/23 (22. 12. 2023), in force 30. 12. 2023, and 10/26
(which changes only čl. 37).
* čl. 33 st. 1: 'Skupština će na prijedlog Povjerenstva za izbor i imenovanje razriješiti člana Neovisnog odbora za izbor i reviziju prije isteka mandata u
  slučajevima ako: a) prestane ispunjavati bilo koji od uvjeta na temelju kojih je imenovan za člana Neovisnog odbora za izbor i reviziju; …'
* čl. 33 st. 4, 5: the commission 'je dužno provjeriti navode u roku od 15 dana' and, if it finds the reason, 'odmah pokreće postupak razrješenja'.
* čl. 29: 'Član Neovisnog odbora za izbor i reviziju može biti svaka osoba koja: … g) nije osuđivana za kazneno djelo; h) protiv koje se ne vodi kazneni
  postupak; …'
* čl. 27 st. 3: the board 'je neovisno tijelo Skupštine koje provodi postupak izbora i smjene policijskog komesara'; čl. 31 st. 1: four years.
Čl. 33 st. 1 tač. g ('nastupe okolnosti suprotne članku 29. ovog Zakona') orders the same dismissal once more; it is not modelled apart.

**The common questions, judged for the group.**
1. *Does 'prestane ispunjavati' cover a conviction during the mandate? Yes.* The member met the condition 'nije osuđivan' when appointed (`metOnAppointment`)
   and, from the day the judgment is final, no longer does. 'Bilo koji od uvjeta' takes in every condition of the list. A person already convicted when
   appointed never met it and cannot cease to: that is the bar on becoming a member (BIH-1793), and is no case here (`not_applies_if_never_met`).
2. *Is a dismissal the assembly 'će' carry out a legal consequence? Yes.* Čl. 118 st. 1 tač. a names the end of a function in a body of authority, and the
   board is a body of the assembly. Čl. 117 st. 3 ('po sili zakona') does not take it out: the cantonal law itself orders the loss, the assembly only carries
   it out, as the authority does that takes away a licence (čl. 118 st. 1 tač. c, a measure somebody must always carry out; BIH-2216). The members are bound:
   'će', no 'može', no secret ballot in the law, no assessment of fitness, and the commission has to start the procedure at once. If the assembly were free to
   keep the member, keeping them would honour both laws (`keeping_honours_both_if_own_decision`).
3. *Is the loss tied to the conviction, or only to a condition of the post?* To the conviction: the condition asks for nothing else. On the other reading
   čl. 117 st. 2 would not speak to it (`no_conflict_if_not_consequence`). The bar on becoming a member (BIH-1793, certified) was read the same way.
4. *Deletion*: a deleted conviction makes the person 'neosuđivan' (KZ čl. 125 st. 7), so the duty is modelled only before it, in favour of no conflict.
5. *Cantonal laws*: as in BIH-1792; on the other reading nothing collides (`no_conflict_if_not_addressed`).

Modelling choices.
* Conduct: whether the assembly ends the function because of the conviction (`onConviction`) or on another ground (`onOtherGround`). KZ forbids only the first.
* The pending proceedings are a ground of their own (čl. 29 tač. h) and no conviction, so KZ čl. 117 does not speak to them. They end with the final judgment;
  the case here is the member still in office on that day.
* 'osuđivan' covers a fine, a suspended sentence, a remitted punishment and prison; a court admonition is left out (`Convicted`), in favour of no conflict.
* `groundBeforeAssembly`: the commission found the ground and put it to the assembly. A condition of the duty where the law gives the commission that part.
* KZ čl. 14 st. 2 is an exception of the federal norm. After prison KZ allows the measure and nothing collides (`no_collision_after_prison`).

**Priority.** Two legal orders: neither the special nor the later law prevails, and no clause of either yields.
-/

namespace BihLaw.Findings.Bih2667

open BihLaw Bih1792

/-- A member of the independent board that selects the head of the police, convicted by a final judgment under the criminal law of the Federation. -/
structure Member where
  /-- The member had no conviction when appointed: the condition was met. -/
  metOnAppointment : Bool
  /-- The judgment became final while the mandate was running, and the member is still in office. -/
  finalDuringMandate : Bool
  /-- The assembly's commission found the ground and put the dismissal to the assembly. -/
  groundBeforeAssembly : Bool
  /-- The conviction: the sanction and what decides on its deletion (KZ čl. 125). The fields of `Case` about a post sought play no part. -/
  conviction : Case
  /-- A child over 14 or a younger adult for whom a special law provides otherwise (KZ čl. 14 st. 2). -/
  specialLawForYoung : Bool
  deriving Repr

/-- What the assembly does with the function. -/
structure Measure where
  /-- Ended because of the conviction. -/
  onConviction : Bool
  /-- Ended on another ground. -/
  onOtherGround : Bool
  deriving Repr, DecidableEq

/-- KZ čl. 14 st. 2: 'osim ako posebnim zakonom nije drukčije propisano'. -/
def young : Exception Member :=
  { source := federalSource "čl. 14 st. 2", holds := fun m => m.specialLawForYoung = true }

/-- KZ čl. 117 st. 2 with čl. 118 st. 1 tač. a (quoted above), under a reading of the common questions. Conditions: a fine, a court admonition, a suspended
sentence or a remitted punishment; a function in a body of authority (every `Member` holds one) running when the judgment became final. Exception: čl. 14
st. 2. Compliant: the function is not ended because of the conviction. -/
def federalUnder (r : Reading) : Norm Member Measure :=
  { source := federalSource "čl. 117 st. 2"
    enacted := 20030801
    scope := fun m => r.addressesCantons = true ∧ r.isConsequence = true ∧ m.conviction.sanction.NoConsequence ∧ m.finalDuringMandate = true
    exceptions := [young]
    deontic := .duty fun _ d => d.onConviction = false }

def federal : Norm Member Measure := federalUnder taken

/-- The shape of the cantonal duty. Conditions: a member who met the condition 'nije osuđivan' when appointed; convicted by a judgment that became final during
the mandate; the conviction not deleted; the ground put to the assembly by its commission, where the law asks for that (`byCommission`). Compliant: the
member is dismissed because of the conviction. -/
def dismissal (src : Source) (inForce : Nat) (byCommission : Bool) : Norm Member Measure :=
  { source := src
    enacted := inForce
    scope := fun m => m.metOnAppointment = true ∧ Convicted m.conviction.sanction ∧ m.finalDuringMandate = true ∧ ¬ m.conviction.Deleted ∧
      (byCommission = true → m.groundBeforeAssembly = true)
    deontic := .duty fun _ d => d.onConviction = true }

/-- Every adult member fined, given a suspended sentence or freed from punishment during the mandate is a case of the conflict. -/
theorem genuineAt {src : Source} {inForce : Nat} {byCommission : Bool} (canton : String) (hj : src.jurisdiction = .canton canton) (m : Member)
    (ha : m.metOnAppointment = true) (hs : m.conviction.sanction.NoConsequence) (hc : Convicted m.conviction.sanction)
    (hm : m.finalDuringMandate = true) (hd : ¬ m.conviction.Deleted) (hg : m.groundBeforeAssembly = true) (hy : m.specialLawForYoung = false) :
    GenuineConflictAt federal (dismissal src inForce byCommission) m := by
  refine ⟨⟨⟨⟨rfl, rfl, hs, hm⟩, ?_⟩, Norm.applies_of_no_exceptions rfl ⟨ha, hc, hm, hd, fun _ => hg⟩, ?_⟩,
    unsettled_of_order_ne (by show Jurisdiction.fbih ≠ src.jurisdiction; rw [hj]; exact Jurisdiction.noConfusion) id id⟩
  · intro e he
    simp only [federal, federalUnder, List.mem_cons, List.not_mem_nil, or_false] at he
    subst he
    exact fun h' => Bool.false_ne_true (hy.symm.trans h')
  · intro d hd'
    have h1 : d.onConviction = false := hd'.1
    have h2 : d.onConviction = true := hd'.2
    exact Bool.false_ne_true (h1.symm.trans h2)

/-- An adult member on the day the judgment becomes final: nothing paid or served yet, so no period of deletion runs. -/
def onFinality (s : Sanction) : Member :=
  { metOnAppointment := true, finalDuringMandate := true, groundBeforeAssembly := true, specialLawForYoung := false
    conviction := { post := .independentBoard, sanction := s, monthsSince := none, deletionBlocked := false, deletedByCourt := false,
                    consequenceEndedByCourt := false, securityMeasure := false, eligible := true } }

theorem onFinality_not_deleted (s : Sanction) : ¬ (onFinality s).conviction.Deleted :=
  fun ⟨_, _, ht, _⟩ => Option.noConfusion ht

/-- The common witness, a fine. -/
theorem genuine_after_fine {src : Source} {inForce : Nat} {byCommission : Bool} (canton : String) (hj : src.jurisdiction = .canton canton) :
    GenuineConflictAt federal (dismissal src inForce byCommission) (onFinality .fine) :=
  genuineAt canton hj _ rfl trivial (by simp [onFinality, Convicted]) rfl (onFinality_not_deleted _) rfl rfl

/-- The common second witness, a suspended sentence. -/
theorem genuine_after_suspended {src : Source} {inForce : Nat} {byCommission : Bool} (canton : String) (hj : src.jurisdiction = .canton canton) :
    GenuineConflictAt federal (dismissal src inForce byCommission) (onFinality .suspended) :=
  genuineAt canton hj _ rfl trivial (by simp [onFinality, Convicted]) rfl (onFinality_not_deleted _) rfl rfl

/-! ## Where nothing collides, and the readings not taken -/

/-- A member convicted before the appointment never met the condition and does not 'cease' to meet it. -/
theorem not_applies_if_never_met {src : Source} {inForce : Nat} {byCommission : Bool} {m : Member} (h : m.metOnAppointment = false) :
    ¬ (dismissal src inForce byCommission).applies m :=
  fun ha => Bool.false_ne_true (h.symm.trans ha.1.1)

/-- After prison KZ čl. 117 st. 2 does not speak, so nothing collides with it, whatever the cantonal norm. -/
theorem no_collision_after_prison {m : Member} (n : Norm Member Measure) (hp : m.conviction.sanction.IsPrison) : ¬ Collide federal n m := by
  rintro ⟨hf, _⟩
  have h1 : m.conviction.sanction.NoConsequence := hf.1.2.2.1
  cases hs : m.conviction.sanction <;> simp_all [Sanction.NoConsequence, Sanction.IsPrison]

/-- If the dismissal were no legal consequence of the conviction, nothing would collide. -/
theorem no_conflict_if_not_consequence (b : Bool) (n : Norm Member Measure) : ¬ GenuineConflict (federalUnder ⟨false, b⟩) n :=
  fun ⟨_, h, _⟩ => Bool.false_ne_true h.1.1.2.1

/-- If the general part did not address cantonal laws, nothing would collide. -/
theorem no_conflict_if_not_addressed (b : Bool) (n : Norm Member Measure) : ¬ GenuineConflict (federalUnder ⟨b, false⟩) n :=
  fun ⟨_, h, _⟩ => Bool.false_ne_true h.1.1.1

/-- The reading not taken: the assembly may dismiss the member or keep them. -/
def asPower (n : Norm Member Measure) : Norm Member Measure := { n with deontic := .permission fun _ _ => True }

/-- On that reading an assembly that keeps the member uses its power and honours KZ. -/
theorem keeping_honours_both_if_own_decision (n : Norm Member Measure) (m : Member) :
    (∃ allows, (asPower n).deontic = .permission allows ∧ allows m ⟨false, false⟩) ∧
      ∃ compliant, federal.deontic = .duty compliant ∧ compliant m ⟨false, false⟩ :=
  ⟨⟨_, rfl, trivial⟩, ⟨_, rfl, rfl⟩⟩

/-! ## Kanton 10 -/

/-- K10 čl. 33 st. 1 tač. a with čl. 29 tač. g (quoted above). Conditions: those of `dismissal`, on the proposal of the commission. -/
def cantonal : Norm Member Measure :=
  dismissal { jurisdiction := .canton "10", rank := .law, act := "Zakon o unutarnjim poslovima Kantona 10",
              gazette := "Narodne novine Hercegbosanske županije 11/23, 10/26", article := "čl. 33 st. 1 tač. a" } 20231230 true

/-- The witness in words: a lawyer without convictions is appointed to the board; during the mandate a court fines them for theft (KZ čl. 286 st. 1: 'novčanom
kaznom ili kaznom zatvora do tri godine') and the judgment becomes final. The commission puts the dismissal to the assembly. Čl. 33 st. 1 tač. a orders the
assembly to dismiss them because of the conviction; KZ čl. 117 st. 2 with čl. 118 st. 1 tač. a lets no such consequence follow a fine. -/
theorem conflict : GenuineConflict federal cantonal := ⟨_, genuine_after_fine "10" rfl⟩

/-- The same after a suspended sentence for theft (open under KZ čl. 62 st. 3: 'kazna zatvora do dvije godine ili novčana kazna'). -/
theorem conflict_suspended : GenuineConflictAt federal cantonal (onFinality .suspended) := genuine_after_suspended "10" rfl

end BihLaw.Findings.Bih2667
