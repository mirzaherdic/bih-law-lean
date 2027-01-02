import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2567: increase for the work of a vacant post in the ŽZH interior ministry: at most 30% (KU čl. 39 st. (6)) vs up to 50% (ZDS čl. 48)

Formalized in MH-1900.

Kolektivni ugovor za djelatnike u Ministarstvu unutarnjih poslova Županije Zapadnohercegovačke (Narodne novine ŽZH 20/24; "KU"), čl. 39:
* st. (6): 'Državnim službenicima i namještenicima koji obavljaju poslove upražnjenog radnog mjesta (odsutnost zbog bolovanja, godišnjeg odmora ili drugih okolnosti) odnosno nadopune, dulje od 30
  dana, plaća se može uvećati do 30%. Visinu uvećanja predlaže neposredno nadređeni.'
* st. (7): on that proposal 'Ministar donosi Rješenje o uvećanju plaće'.

Zakon o državnim službenicima u tijelima državne službe u Županiji Zapadnohercegovačkoj (Narodne novine ŽZH 16/08, 7/09, 8/12, 8/13; "ZDS"), čl. 48:
* st. 1: 'U slučaju da se u tijelu državne službe ne može popuniti radno mjesto državnog službenika zbog nemogućnosti osiguravanja kadrova, državni službenik koji privremeno obavlja posao tog radnog
  mjesta, ima pravo na povećanje plaće do 50%, u ovisnosti od obujma posla koje će obavljati na tom radnom mjestu.'
* st. 2: when the competition is asked for, was held without result, or the holder is on a longer sick or maternity leave or otherwise absent.
* st. 3: at most six months from the decision.
* st. 4: 'rješenja koje donosi rukovoditelj tijela državne službe. U tom rješenju se utvrđuje … procent povećanja plaće'.

So one person, the minister, sets the percentage under both acts: ZDS lets the decision go up to 50% as the extent of the work calls for, KU stops at 30%. This is a permission against a limit. A mere higher
limit would not collide, but ZDS also gives the power to set the amount and ties it to the work. Up to 30% both are kept (`no_collision_to_30`).

**Priority.** An agreement regulates rights 'sukladno zakonu i drugim propisima' (ŽZH Zakon o radu čl. 140 st. 1), so it stands below the law. KU čl. 3 st. (3) ('najpovoljnije pravo') stands in the
lower act; here it would even favour the law. ZDS čl. 54 applies collective agreements to civil servants 'osim ako ovim Zakonom nije drugačije utvrđeno'. It names the law as the norm to apply, as
the hierarchy does, and is read as ZPS čl. 97 in BIH-2521 to 2524: it does not cure the lower rule. An inference: read as an exception that takes the case out of KU, nothing is left
(`not_genuine_if_excluded`).

**Time.** KU is in force from 11. 9. 2024 (čl. 67). The pay provisions of ZDS ended for the cantonal bodies on 1. 6. 2026 (pay law 14/26 čl. 57 st. (1) f), 60), before KU's 24 months did. Both dates are
in the norms' `scope`. The unread amendment of KU (16/26) was made on 25. 5. 2026 and does not reach this time.

Conduct: the percentage of the increase in the minister's decision.
-/

namespace BihLaw.Findings.Bih2567

open BihLaw

def agreementAct : String := "Kolektivni ugovor za djelatnike u Ministarstvu unutarnjih poslova Županije Zapadnohercegovačke"

def agreementSource (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .bylaw, act := agreementAct,
    gazette := "Narodne novine Županije Zapadnohercegovačke 20/24", article }

def lawAct : String := "Zakon o državnim službenicima u tijelima državne službe u Županiji Zapadnohercegovačkoj"

def lawSource (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := lawAct,
    gazette := "Narodne novine Županije Zapadnohercegovačke 16/08, 7/09, 8/12, 8/13", article }

/-- A civil servant of the ministry also does the work of another civil servant's post. -/
structure VacantPost where
  /-- the post cannot be filled for want of staff, in a case of ZDS čl. 48 st. 2 -/
  cannotBeFilled : Bool
  /-- how long the work is done, in days -/
  days : Nat
  /-- the percentage the extent of the work calls for, as the minister finds it (ZDS čl. 48 st. 1, 4) -/
  warranted : Nat
  /-- the day of the decision, as `YYYYMMDD` -/
  date : Nat
  deriving Repr

/-- KU čl. 39 st. (6) (quoted above): the increase is at most 30%.

Conditions: the work of a vacant post for more than 30 days, within the time of the agreement. -/
def agreement : Norm VacantPost Nat :=
  { source := agreementSource "čl. 39 st. 6"
    enacted := 20240911
    scope := fun m => 30 < m.days ∧ 20240911 ≤ m.date ∧ m.date < 20260911
    overrides := fun src => src.act = lawAct
    deontic := .duty fun _ percent => percent ≤ 30 }

theorem agreement_applies (m : VacantPost) (h : 30 < m.days ∧ 20240911 ≤ m.date ∧ m.date < 20260911) : agreement.applies m :=
  Norm.applies_of_no_exceptions rfl h

/-- ZDS čl. 48 (quoted above): the decision may give the increase the extent of the work calls for, up to 50%.

Conditions: the post cannot be filled for want of staff, a case of st. 2; at most six months (st. 3, here 184 days); before the day the article ended for the cantonal bodies. -/
def law : Norm VacantPost Nat :=
  { source := lawSource "čl. 48 st. 1"
    enacted := 20081118
    scope := fun m => m.cannotBeFilled = true ∧ m.days ≤ 184 ∧ m.date < 20260601
    deontic := .permission fun m percent => percent = m.warranted ∧ percent ≤ 50 }

theorem law_applies (m : VacantPost) (h : m.cannotBeFilled = true ∧ m.days ≤ 184 ∧ m.date < 20260601) : law.applies m :=
  Norm.applies_of_no_exceptions rfl h

/-- Every case is one where the work calls for more than 30% and at most 50%, for more than 30 days. -/
theorem collide_above_30 (m : VacantPost) (hf : m.cannotBeFilled = true) (hd : 30 < m.days ∧ m.days ≤ 184) (hw : 30 < m.warranted ∧ m.warranted ≤ 50)
    (ht : 20240911 ≤ m.date ∧ m.date < 20260601) : Collide law agreement m := by
  refine ⟨law_applies m ⟨hf, hd.2, ht.2⟩, agreement_applies m ⟨hd.1, ht.1, by omega⟩, m.warranted, ⟨rfl, hw.2⟩, ?_⟩
  intro h
  have h' : m.warranted ≤ 30 := h
  omega

/-- A competition failed; from October 2025 a civil servant does all the work of the post as well for 90 days, and the minister finds that it calls for 50%. -/
def witness : VacantPost := { cannotBeFilled := true, days := 90, warranted := 50, date := 20251001 }

theorem unsettled : ¬ Settled law agreement ∧ ¬ Settled agreement law :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- A civil servant does all the work of a vacant post for 90 days from October 2025: the law lets the minister grant 50%, the agreement stops at 30%. The agreement stands below the law, so no
reconciling rule decides. -/
theorem conflict : GenuineConflict law agreement :=
  ⟨witness, collide_above_30 witness rfl (by decide) (by decide) (by decide), unsettled⟩

/-- *Lex superior*: where they collide the law is the norm to apply. -/
theorem law_prevails : Prevails law agreement witness :=
  (superior_beats_posterior (a := law) (b := agreement) rfl (by decide) (fun h => h) (fun h => h)
    (law_applies witness (by decide)) (agreement_applies witness (by decide))).2

/-- Control: where the work calls for at most 30%, both are kept. -/
theorem no_collision_to_30 (m : VacantPost) (h : m.warranted ≤ 30) : ¬ Collide law agreement m := by
  intro ⟨_, _, percent, ⟨hw, _⟩, hn⟩
  apply hn
  show percent ≤ 30
  omega

/-- Control, the other reading of ZDS čl. 54: it takes what the law regulates out of the agreement. -/
def agreementExcluded : Norm VacantPost Nat :=
  { agreement with exceptions := [{ source := lawSource "čl. 54", holds := fun m => m.cannotBeFilled = true ∧ m.days ≤ 184 ∧ m.date < 20260601 }] }

theorem not_genuine_if_excluded : ¬ GenuineConflict law agreementExcluded :=
  fun ⟨_, h⟩ => not_genuine_of_defeated (Or.inr ⟨_, List.mem_singleton.2 rfl, h.1.1.1⟩) h

end BihLaw.Findings.Bih2567
