import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0156: a request on a proposal issued before 69/24: decided under 49/23 (čl. 16) vs under the procedure of 69/24 (čl. 16a)

RS Правилник о условима и поступку за обезбјеђивање медицинске рехабилитације (Službeni glasnik
Republike Srpske 69/24, 53/26), čl. 16 and čl. 16a (inserted by 53/26 čl. 5), with the rulebook it
repealed (49/23) and the List of 69/24 (Прилог 1, as first published and as replaced by 53/26).
Proved here (MH-468); the finding stays a candidate until its cross-check.

Both articles take the requests for medical rehabilitation 'који су Фонду поднесени према
приједлозима који су издати прије ступања на снагу овог правилника'. čl. 16 orders them decided
'у складу са Правилником … број 49/23'; čl. 16a 'у складу са поступком прописаним Правилником …
број 69/24'. The two procedures give different handling to one kind of request: a first
rehabilitation after a stroke (List row 'I60 I61 I63 G81 G83') in a specialised institution in RS.

* 49/23 čl. 7 st. 1 names I60, I61, I63, G81 and G83 among the diagnoses for which the specialist
  gives the proposal on the form of its Прилог 2; the insured person files the request with the
  Fund (st. 2), the Commission of medical consultants assesses it (st. 4) and the head of the branch
  decides by a rješenje (st. 6). It does not tell a first rehabilitation from a renewal, and its
  List cannot make the distinction: 49/23 čl. 4 st. 2 lists what the List contains (doctor,
  documentation, time limits for use, duration), not the manner of referral.
* Under 69/24 the Fund's procedure applies only 'Када је у складу са Листом … прописано да је … потребно
  претходно одобрење Фонда' (čl. 7 st. 1); otherwise the chosen doctor issues the referral on the
  specialist's findings (čl. 6 st. 2). Its List (čl. 4 st. 2: 'начин упућивања за прву рехабилитацију
  и за обнову') says 'НЕ' in 'Претходно одобрење - Рјешење Фонда' for a first rehabilitation after a
  stroke and 'ДА' for its renewal; for G35 (multiple sclerosis) 'ДА' for both. The List of 53/26 says
  the same in these rows, so it does not matter whether 'број 69/24' names the List as first
  published or as amended.

So for a first rehabilitation after a stroke, čl. 16 requires a decision of the Fund on the merits,
and čl. 16a a referral by the chosen doctor without one (`collide`). For a renewal, or for multiple
sclerosis, both lead to a decision of the Fund and nothing collides (`no_collision_renewal`,
`no_collision_ms`).

Readings of 'овог правилника' in čl. 16a (`Reading`). 53/26 čl. 5 inserts čl. 16a into the base
rulebook ('Послије члана 16. додаје се нови члан 16а'), so read literally it names 69/24, in force
from 14. 8. 2024, as in čl. 16: the two articles have the same conditions, are of one act, and have
no clause on priority, so no rule reconciles them (`conflict`, `unsettled_within_act`). Read as
53/26's own transitional rule (proposals issued before 53/26 took effect, 20. 6. 2026), čl. 16a
covers more than čl. 16, and *lex specialis* settles the collision for čl. 16 (`settled_intended`):
49/23 for proposals before 14. 8. 2024, 69/24 as first published for later ones. The intended
reading is the likely one; the finding is a conflict on the literal reading only.

Modelling choices, applied to both norms alike: the situation type has only requests filed with the
Fund for rehabilitation in a specialised institution in RS (49/23 čl. 7, 69/24 čl. 3 t. 1), on a
specialist's proposal, for a first rehabilitation or a renewal after a stroke or for multiple
sclerosis, within the List's time limits for use and with no contraindication (čl. 4 st. 3 of both),
decided on or after 20. 6. 2026 (when both articles govern; in practice a procedure left open or
reopened after an appeal or a court annulment). The date of the proposal is given by its band:
before 14. 8. 2024, from then to 19. 6. 2026, or later.
-/

namespace BihLaw.Findings.Bih0156

/-- When the proposal was issued. -/
inductive Issued where
  /-- Before 69/24 entered into force (14. 8. 2024). -/
  | before69
  /-- From 14. 8. 2024 until 53/26 took effect (20. 6. 2026). -/
  | before53
  /-- On or after 20. 6. 2026. -/
  | after53
  deriving DecidableEq, Repr

/-- The diagnosis, as the List of 69/24 groups it. Both are named in 49/23 čl. 7 st. 1. -/
inductive Diagnosis where
  /-- Row 'I60 I61 I63 G81 G83': after a cerebrovascular insult. -/
  | stroke
  /-- Row 'G 35': multiple sclerosis. -/
  | ms
  /-- Row 'M40': hyperkyphosis (added in MH-478). -/
  | hyperkyphosis
  deriving DecidableEq, Repr

/-- A pending request for medical rehabilitation filed with the Fund. -/
structure Request where
  issued : Issued
  diagnosis : Diagnosis
  /-- A renewal ('Обнова рехабилитације') rather than a first rehabilitation. -/
  renewal : Bool
  deriving Repr

/-- How the request is handled. -/
inductive Handling where
  /-- The Commission of medical consultants assesses it and the head of the branch decides by a
  rješenje (49/23 čl. 7 st. 4–6; 69/24 čl. 7 st. 5–7). -/
  | fundDecision
  /-- No decision of the Fund on the merits: the chosen doctor issues the referral on the
  specialist's findings (69/24 čl. 6 st. 2). -/
  | referral
  deriving DecidableEq, Repr

/-- The List of 69/24 (and of 53/26), column 'Претходно одобрење - Рјешење Фонда': row 'I60 I61
I63 G81 G83' "… | до шест мјесеци након постављања дијагнозе | НЕ | до 28 дана | … | сваке друге
године на основу функционалног статуса | ДА | до 14 дана"; row 'G 35' "… | ДА | до 21 дан | … |
сваке године | ДА | до 14 дана". -/
def priorApproval69 : Diagnosis → Bool → Bool
  | .stroke, renewal => renewal
  | .ms, _ => true
  | .hyperkyphosis, _ => false

/-- The handling 69/24 prescribes (čl. 6 st. 2, čl. 7 st. 1). -/
def procedure69 (r : Request) : Handling :=
  if priorApproval69 r.diagnosis r.renewal then .fundDecision else .referral

/-- The handling 49/23 prescribes: both diagnoses are in its čl. 7 st. 1. -/
def procedure49 (_ : Request) : Handling := .fundDecision

/-- The two readings of 'овог правилника' in čl. 16a. -/
inductive Reading where
  /-- The rulebook čl. 16a is an article of: 69/24, in force from 14. 8. 2024. -/
  | literal
  /-- The amending rulebook 53/26, in force from 20. 6. 2026. -/
  | intended
  deriving DecidableEq, Repr

/-- Whether the proposal was issued before the rulebook čl. 16a names took effect. -/
def Reading.before : Reading → Issued → Bool
  | .literal, i => i == .before69
  | .intended, i => i == .before69 || i == .before53

def source (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw,
    act := "Правилник о условима и поступку за обезбјеђивање медицинске рехабилитације",
    gazette := "Službeni glasnik Republike Srpske 69/24, 53/26", article }

/-- čl. 16: "У поступцима по захтјевима за обезбјеђивање медицинске рехабилитације из средстава
обавезног здравственог осигурања који су Фонду поднесени према приједлозима који су издати прије
ступања на снагу овог правилника одлучиће се у складу са Правилником о условима и поступку за
обезбјеђивање медицинске рехабилитације (“Службени гласник Републике Српске”, број 49/23)."

Conditions encoded: the request was filed with the Fund (the situation type) on a proposal issued
before 69/24 entered into force (14. 8. 2024, its čl. 19). Compliant: the handling 49/23 prescribes;
49/23 čl. 7 st. 1: "… за дијагнозе наведене у листи из члана 4. став 1. овог правилника: G20, G35,
G37.3, I60, I61, I63, G81, G82, G83, … доктор медицине специјалиста … даје приједлог …", st. 6: "На
основу приједлога Комисије из става 4. овог члана рјешење доноси руководилац територијално надлежне
филијале Фонда." -/
def under49 : Norm Request Handling :=
  { source := source "čl. 16"
    scope := fun r => r.issued = .before69
    deontic := .duty fun r h => h = procedure49 r }

/-- čl. 16a: "У поступцима по захтјевима за обезбјеђивање медицинске рехабилитације из средстава
обавезног здравственог осигурања који су Фонду поднесени према приједлозима који су издати прије
ступања на снагу овог правилника, одлучиће се у складу са поступком прописаним Правилником о
условима и поступку за обезбјеђивање медицинске рехабилитације (“Службени гласник Републике
Српске”, број 69/24)."

Conditions encoded: the request was filed with the Fund on a proposal issued before 'овог
правилника' took effect, on the reading. Compliant: the handling 69/24 prescribes; čl. 7 st. 1:
"Када је у складу са Листом из члана 4. став 1. овог правилника прописано да је за обезбјеђивање
медицинске рехабилитације потребно претходно одобрење Фонда, доктор медицине специјалиста … даје
приједлог …"; čl. 6 st. 2: "На основу налаза и мишљења из става 1. овог члана, изабрани доктор
медицине код кога је осигурано лице регистровано у тиму породичне медицине у складу са Листом из
члана 4. став 1. овог правилника издаје упутницу и договара термин спровођења медицинске
рехабилитације." -/
def under69 (rd : Reading) : Norm Request Handling :=
  { source := source "čl. 16a"
    scope := fun r => rd.before r.issued = true
    deontic := .duty fun r h => h = procedure69 r }

/-- Witness: a first rehabilitation after an ischaemic stroke (I63), proposed by a specialist on
the form of 49/23 before 14. 8. 2024 and filed with the Fund, decided after 20. 6. 2026 (say after
the court annulled the Fund's first decision). čl. 16 requires the Fund to decide it (49/23 čl. 7);
čl. 16a, with the List of 69/24 ('НЕ' for a first rehabilitation after a stroke), a referral by the
chosen doctor without a decision of the Fund. -/
def witness : Request := ⟨.before69, .stroke, false⟩

theorem collide (rd : Reading) : Collide under49 (under69 rd) witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl ?_, ?_⟩
  · cases rd <;> rfl
  · intro h ⟨h1, h2⟩
    rw [h1] at h2
    exact absurd h2 (by decide)

/-- On the literal reading the two articles have the same conditions, are of one act, rank and
legal order, and neither has a clause on priority: no rule reconciles them. -/
theorem conflict : GenuineConflict under49 (under69 .literal) :=
  ⟨witness, collide .literal, unsettled_within_act rfl rfl
    (fun r => by
      show r.issued = .before69 ↔ (r.issued == .before69) = true
      cases r.issued <;> decide)
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- On the intended reading čl. 16's conditions are strictly narrower than čl. 16a's (a proposal
issued in 2025 falls under čl. 16a only): *lex specialis* settles the collision for čl. 16. -/
theorem settled_intended : Settled under49 (under69 .intended) :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun r (h : r.issued = .before69) => by
        show (r.issued == .before69 || r.issued == .before53) = true
        rw [h]; rfl,
      ⟨⟨.before53, .stroke, false⟩, rfl, fun h => by cases h⟩⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_intended : ∀ r, ¬ GenuineConflictAt under49 (under69 .intended) r :=
  fun _ => not_genuine_of_settled (.inl settled_intended)

/-- For a renewal after a stroke or for multiple sclerosis both procedures lead to a decision of the
Fund (not for hyperkyphosis: `conflict_renewal`). -/
theorem no_collision_renewal (rd : Reading) (r : Request) (h : r.renewal = true)
    (hd : r.diagnosis ≠ .hyperkyphosis) :
    ¬ Collide under49 (under69 rd) r := by
  intro ⟨_, _, hc⟩
  apply hc .fundDecision
  refine ⟨rfl, ?_⟩
  show Handling.fundDecision = procedure69 r
  unfold procedure69 priorApproval69
  cases hr : r.diagnosis with
  | stroke => simp [h]
  | ms => simp
  | hyperkyphosis => exact absurd hr hd

/-- For multiple sclerosis both procedures lead to a decision of the Fund. -/
theorem no_collision_ms (rd : Reading) (r : Request) (h : r.diagnosis = .ms) :
    ¬ Collide under49 (under69 rd) r := by
  intro ⟨_, _, hc⟩
  apply hc .fundDecision
  refine ⟨rfl, ?_⟩
  show Handling.fundDecision = procedure69 r
  unfold procedure69 priorApproval69
  simp [h]

/-! ## Added in MH-478 (cross-check)

The List of 49/23 (Prilog 1, in `corpus/` from MH-473) writes "доношење рјешења Фонда на основу приједлога
Комисије стручно-медицинских консултаната" for the renewal only in the row 'I60 I61 I63 G81 G82 G83', not for
the first rehabilitation. Read with its List, 49/23 would not send a first rehabilitation after a stroke to
the Fund either, and `witness` would fall away; `procedure49` above follows the words of 49/23 čl. 7 st. 1.
A witness on which article and List agree: a renewal for hyperkyphosis. 49/23 čl. 7 st. 1 lists M40, and its
List row M40 reads "Обнова рехабилитације по потреби, зависно од функционалног статуса – доношење рјешења
Фонда на основу приједлога Комисије стручно-медицинских консултаната"; the Lists of 69/24 and 53/26 give the
M40 renewal ("по потреби, зависно од функционалног статуса") "НЕ" in 'Претходно одобрење - Рјешење Фонда'.
M40's first rehabilitation is for children ("за дјецу до 18 година"); the renewal witness is an adult. -/

/-- Witness: an adult's renewal for hyperkyphosis (M40), proposed before 14. 8. 2024 and filed with the
Fund, decided after 20. 6. 2026. čl. 16: a decision of the Fund (49/23 čl. 7 st. 1 and its List); čl. 16a:
a referral without one ('НЕ'). -/
def witnessRenewal : Request := ⟨.before69, .hyperkyphosis, true⟩

theorem collide_renewal (rd : Reading) : Collide under49 (under69 rd) witnessRenewal := by
  refine ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl ?_, ?_⟩
  · cases rd <;> rfl
  · intro h ⟨h1, h2⟩
    rw [h1] at h2
    exact absurd h2 (by decide)

/-- The conflict on the renewal witness, which does not depend on reading 49/23 čl. 7 st. 1 against its
List. -/
theorem conflict_renewal : GenuineConflict under49 (under69 .literal) :=
  ⟨witnessRenewal, collide_renewal .literal, unsettled_within_act rfl rfl
    (fun r => by
      show r.issued = .before69 ↔ (r.issued == .before69) = true
      cases r.issued <;> decide)
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Findings.Bih0156
