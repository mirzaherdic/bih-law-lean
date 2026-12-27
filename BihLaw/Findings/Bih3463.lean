import BihLaw.Findings.Bih1861
import BihLaw.Findings.Bih2374

/-!
# BIH-3463: detention of a judge in Unsko-sanski kanton: allowed on the grounds of the law alone (FBiH Zakon o krivičnom postupku čl. 153 st. 1, 146 st. 1, 148 st. 1) vs never without prior approval of the president of the cantonal court (Constitution of the canton čl. V.C.8 st. 2, 3)

Formalized in MH-2422. The question of BIH-1861 for judges instead of deputies: the federal norms and their open terms are those of `BihLaw.Findings.Bih1861`,
whose header quotes the articles of the Zakon o krivičnom postupku (ZKP).

Ustav Unsko-sanskog kantona (official consolidated text 1/04, with 11/04, which left these articles alone):
* čl. V.C.8 st. 2: 'Sudac suda u Kantonu ne može biti pritvoren ni lišen slobode bez predhodnog odobrenja predsjednika najvišeg suda Kantona.'
* st. 3: 'Predsjednik najvišeg suda Kantona ne može biti pritvoren ni lišen slobode bez predhodnog odobrenja sjednice tog suda.' Čl. V.C.9: that court is the
  Kantonalni sud Unsko-sanskog kantona.
* čl. V.C.14 st. 3 and VI.17 st. 3: 'Uslovi obavljanja funkcije, uključujući (i) imunitet … utvrđuju se zakonom Federacije.'

Zakon o Visokom sudskom i tužilačkom vijeću BiH čl. 87 st. 1: a judge may not be 'krivično gonjen, uhapšen ili zadržan u pritvoru … za mišljenja koja daje ili za
odluke koje donese u okviru svojih službenih dužnosti'.

Modelling choices.
* St. 2 and 3 are not limited to acts in office; only st. 1 is. The approval must come before ('predhodnog').
* **Whom they bind.** They name no body. The words are passive and without limit, so they are read as binding whoever would take the liberty. Whether a canton's
  constitution can bind bodies in criminal procedure is a doubt about its validity; the texts collide either way.
* **Opinions and decisions in office**: there the state law itself forbids arrest and detention. It is an exception of the federal norms (`stateImmunity`), and the
  witness is a bribe.
* **ZKP čl. 223** speaks of approvals 'za krivično gonjenje' and of the prosecutor's steps, not of an arrest. The other reading: `no_collision_if_223_extends`.
* **Čl. 8 of the law on immunity** (19/03) ended 'prethodne proceduralne zabrane krivičnog gonjenja ili pokretanja parničnog postupka'. A judge can be investigated,
  charged and tried at liberty without this approval, so it is no such bar (as in BIH-1861). The other reading: `no_collision_if_repealed`.
* **Čl. V.C.14 st. 3 and VI.17 st. 3** are not taken as a clause by which čl. V.C.8 gives way to the ZKP. They do not say so, and the ZKP is not the law that
  'utvrđuje imunitet' of judges: it has no rule on it, and the federal law on immunity (čl. 3) does not name judges. But the ZKP is a 'zakon Federacije', so
  if they are read as such a clause and its silence as an answer, the pair is settled for it (`settled_if_left_to_federation_law`). This is a doubt BIH-1861 does
  not have.
* **Priority.** Two legal orders (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih3463

open BihLaw.Findings.Bih1861 (Measure policeArrest courtDetention groundsForSuspicion reasonableSuspicion necessity procedureSource immunitySource)

/-- The office of the suspect. -/
inductive Post where
  /-- 'Sudac suda u Kantonu', the president of the cantonal court left to st. 3. -/
  | judge
  /-- 'Predsjednik najvišeg suda Kantona'. -/
  | courtPresident
  | other
  deriving DecidableEq, Repr

/-- The criminal case of BIH-1861 (its fields on deputies stay `false`) with what matters for a judge. -/
structure Case where
  base : Bih1861.Case
  post : Post
  /-- Suspected for an opinion or a decision given in office (state law čl. 87 st. 1). -/
  opinionOrDecision : Bool
  /-- Prior approval of the president of the cantonal court. -/
  presidentApproved : Bool
  /-- Prior approval of the session of the cantonal court. -/
  sessionApproved : Bool
  deriving Repr

/-- State law čl. 87 st. 1 (quoted above): no arrest or detention for opinions and decisions in office. -/
def stateImmunity : Exception Case :=
  { source := Bih2374.stateLaw "čl. 87 st. 1", holds := fun s => s.post ≠ .other ∧ s.opinionOrDecision = true }

/-- A federal norm of BIH-1861 on the larger situation, allowing the measure `m`. -/
def lift (n : Norm Bih1861.Case Measure) (m : Measure) : Norm Case Measure :=
  { source := n.source
    enacted := n.enacted
    scope := fun s => n.scope s.base
    exceptions := [stateImmunity]
    deontic := .permission fun _ x => x = m }

def constitution (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .constitution,
    act := "Ustav Unsko-sanskog kantona",
    gazette := "Službeni glasnik Unsko-sanskog kantona 1/04 (prečišćeni tekst; Sl. list 1/95, 2/97, Sl. glasnik 9/99, 5/00, 3/03, 11/03), 11/04",
    article }

/-- Čl. V.C.8 st. 2 (quoted above). Conditions encoded: a judge of a court in the canton; the president of the cantonal court has not approved. -/
def judgeNeedsApproval : Norm Case Measure :=
  { source := constitution "čl. V.C.8 st. 2"
    scope := fun s => s.post = .judge ∧ s.presidentApproved = false
    deontic := .duty fun _ m => m = .atLiberty }

/-- Čl. V.C.8 st. 3 (quoted above). Conditions encoded: the president of the cantonal court; the session of the court has not approved. -/
def presidentNeedsApproval : Norm Case Measure :=
  { source := constitution "čl. V.C.8 st. 3"
    scope := fun s => s.post = .courtPresident ∧ s.sessionApproved = false
    deontic := .duty fun _ m => m = .atLiberty }

/-- A suspect in hiding, for an offence with up to five years of prison; the prosecutor has moved for detention and nobody has approved anything. -/
def suspect : Bih1861.Case :=
  { deputy := false, approved := false, inHiding := true, motion := true, heard := true, maxSentence := 5 }

/-- A judge suspected of a bribe, in the office `p`. -/
def witness (p : Post) : Case :=
  { base := suspect, post := p, opinionOrDecision := false, presidentApproved := false, sessionApproved := false }

theorem lift_applies {n : Norm Bih1861.Case Measure} (m : Measure) (p : Post) (h : n.scope suspect) : (lift n m).applies (witness p) := by
  refine ⟨h, ?_⟩
  intro e he hs
  simp only [lift, List.mem_singleton] at he
  subst he
  exact Bool.noConfusion hs.2

/-- A judge of a municipal court, suspected of taking a bribe, is in hiding; the police find the judge at night and have grounds for suspicion. ZKP čl. 153
st. 1 lets them take the judge's liberty at once; čl. V.C.8 st. 2 forbids it before the president of the cantonal court approves. -/
theorem conflict (h : Determined [groundsForSuspicion] suspect) : GenuineConflict (lift policeArrest .arrest) judgeNeedsApproval :=
  ⟨witness .judge,
    ⟨lift_applies _ _ ⟨h _ (List.mem_singleton.2 rfl), Or.inl (Or.inl rfl)⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
      ⟨.arrest, rfl, by decide⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The same for the court that orders detention on the prosecutor's motion. -/
theorem conflict_detention (hs : reasonableSuspicion.Holds suspect) (hn : necessity.Holds suspect) :
    GenuineConflict (lift courtDetention .detention) judgeNeedsApproval :=
  ⟨witness .judge,
    ⟨lift_applies _ _ ⟨hs, Or.inl (Or.inl rfl), hn, rfl, Or.inl rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
      ⟨.detention, rfl, by decide⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The same arrest of the president of the cantonal court (st. 3). -/
theorem conflict_president (h : Determined [groundsForSuspicion] suspect) :
    GenuineConflict (lift policeArrest .arrest) presidentNeedsApproval :=
  ⟨witness .courtPresident,
    ⟨lift_applies _ _ ⟨h _ (List.mem_singleton.2 rfl), Or.inl (Or.inl rfl)⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
      ⟨.arrest, rfl, by decide⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-! ## Controls -/

/-- With the approval, for a person who is no judge, or for an opinion or decision in office, nothing collides. -/
theorem no_collision (s : Case) (h : s.presidentApproved = true ∨ s.post = .other ∨ s.opinionOrDecision = true) :
    ¬ Collide (lift policeArrest .arrest) judgeNeedsApproval s := by
  intro hc
  obtain ⟨hp, ha⟩ := hc.2.1.1
  rcases h with h | h | h
  · rw [h] at ha; cases ha
  · rw [h] at hp; cases hp
  · exact hc.1.2 stateImmunity (List.Mem.head _) ⟨by rw [hp]; decide, h⟩

/-- If ZKP čl. 223 (approval 'za krivično gonjenje') reached an arrest by analogy, the federal law itself would give way. -/
theorem no_collision_if_223_extends (s : Case) :
    ¬ Collide { lift policeArrest .arrest with
        exceptions := [{ source := procedureSource "čl. 223", holds := fun s => s.post = .judge ∧ s.presidentApproved = false }] }
      judgeNeedsApproval s :=
  fun hc => hc.1.2 _ (List.Mem.head _) hc.2.1.1

/-- If čl. 8 of the law on immunity had ended the approval, nothing would be left to collide. -/
theorem no_collision_if_repealed (s : Case) :
    ¬ Collide (lift policeArrest .arrest)
      { judgeNeedsApproval with exceptions := [{ source := immunitySource "čl. 8", holds := fun _ => True }] } s :=
  fun hc => hc.2.1.2 _ (List.Mem.head _) trivial

/-- Čl. V.C.8 st. 2 read as giving way to any law of the Federation (čl. V.C.14 st. 3, VI.17 st. 3). -/
def judgeNeedsApprovalUnlessLaw : Norm Case Measure :=
  { judgeNeedsApproval with yields := fun src => src.jurisdiction = .fbih ∧ src.rank = .law }

/-- On that reading the pair is settled for the ZKP. -/
theorem settled_if_left_to_federation_law : Settled (lift policeArrest .arrest) judgeNeedsApprovalUnlessLaw := by
  refine ⟨⟨.express, rfl, Or.inl ⟨rfl, rfl⟩⟩, ?_⟩
  have order : Jurisdiction.canton "Unsko-sanski" ≠ .fbih := by decide
  intro β hp
  cases β with
  | specialis => exact order hp.1
  | posterior => exact order hp.1
  | express => exact hp.elim (fun h => h) (fun h => h.1)
  | superior =>
    rcases hp.1 with h | h | h
    · exact order h.1
    · exact absurd (show Jurisdiction.canton "Unsko-sanski" = .state from h.1) (by decide)
    · exact h

end BihLaw.Findings.Bih3463
