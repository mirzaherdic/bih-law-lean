import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0157, cross-check (MH-446)

Second formalization, written without reading `BihLaw.Findings.Bih0157` or the finding's
explanation (docs/method.md, "Cross-check"). Written from the claim and the text in
`corpus/rs/zakon-o-obaveznom-zdravstvenom-osiguranju/` and
`corpus/rs/pravilnik-o-postupku-utvrdjivanja-privremene-sprijecenosti-za-rad/`.

**The law.** Zakon o obaveznom zdravstvenom osiguranju (Službeni glasnik Republike Srpske 93/22,
132/22, 67/26; no official consolidated text; čl. 80 as 93/22 enacted it, neither amending law
changes it):

* čl. 80: "Prvostepena komisija za ocjenu privremene spriječenosti za rad dužna je da predloži
  doktoru medicine specijalisti porodične medicine kod kojeg je lice registrovano da osiguranika prije
  isteka šest mjeseci neprekidne privremene spriječenosti za rad, osim u slučaju da je uzrok privremene
  spriječenosti za rad medicinsko stanje povezano sa trudnoćom, uputi da sa potrebnom medicinskom
  dokumentacijom podnese zahtjev nadležnoj ustanovi za penzijsko i invalidsko osiguranje radi ocjene
  radne sposobnosti …".
* čl. 74 st. 2 and st. 7 t. 2: the first-instance commission establishes temporary incapacity that
  lasts uninterruptedly longer than 30 days (so it is the body that sees the insured before six months).
* čl. 76 st. 5–6: the Fund's Management Board, with the minister's consent, prescribes the procedure
  for establishing temporary incapacity by rulebook.

**The bylaw.** Правилник о поступку утврђивања привремене спријечености за рад (Službeni glasnik
Republike Srpske 82/26; adopted under ZZO čl. 76 st. 5 and čl. 101 t. 3; no amendment):

* čl. 16 st. 1: "Првостепена комисија, када сматра да је то потребно, дужна је да предложи изабраном
  доктору медицине у тиму породичне медицине да осигураника код којег је спровођено болничко лијечење
  и/или стационарна медицинска рехабилитација, прије истека шест мјесеци непрекидне привремене
  спријечености за рад, упути да … поднесе захтјев надлежној установи за пензијско и инвалидско
  осигурање ради оцјене радне способности …".
* čl. 16 st. 2: "Одредба става 1. овог члана не односи се на осигуранике код којих је узрок привремене
  спријечености за рад медицинско стање повезано са трудноћом."

**The collision.** An insured person (not pregnant) has been temporarily unable to work without
interruption for five months; the first-instance commission assesses the incapacity; the person has
had no hospital treatment and no inpatient medical rehabilitation. The law binds the commission to
propose, before six months run out, that the chosen doctor refer the person to the pension insurer
for a work-capacity assessment. The bylaw binds it to propose only for persons who had hospital
treatment or inpatient rehabilitation, and then only "when it considers it necessary"; for this
person it leaves the commission free not to propose. The bylaw allows the commission not to propose;
the law makes that unlawful. A bylaw against its law, neither yielding: genuine (`conflict`); the law
is applied (`law_prevails`).

**Readings.**

* The permission is read *a contrario* from čl. 16 st. 1: the rulebook, which ZZO čl. 76 st. 5–6
  makes the act on this procedure, states when the commission is bound ("када сматра да је то
  потребно", "код којег је спровођено болничко лијечење и/или стационарна медицинска рехабилитација")
  and so leaves it free outside those cases. Without that reading the bylaw would only repeat part of
  the law's duty, and a narrower duty never collides with a broader one (`no_collision_without_a_contrario`
  shows the point: as two duties they can both be met by proposing).
* The condition "када сматра да је то потребно" is the commission's own judgement, an open term. It is
  not needed: the witness takes the other condition, a person without hospital treatment or inpatient
  rehabilitation, for whom the bylaw imposes no duty whatever the commission thinks. So the permission
  is encoded on that branch only (a narrower permission than the bylaw gives, which can only make a
  conflict harder to prove), and the module uses no `OpenTerm`. Where the person had hospital
  treatment and the commission does not consider a proposal necessary, the bylaw would collide too, but
  only on the commission's determination; that case is not proved here.
* "prije isteka šest mjeseci neprekidne privremene spriječenosti za rad" is a time limit on the conduct
  in both texts alike: the situation is a case of ongoing uninterrupted incapacity before six months
  run out, assessed by the first-instance commission; the conduct is whether the commission makes the
  proposal in time.
* Pregnancy: the law excludes it in the same sentence, the bylaw in st. 2 ("не односи се"). Both are
  encoded alike as a condition (no pregnancy-related cause); the witness has none.
* ZZO čl. 80 names "doktoru medicine specijalisti porodične medicine kod kojeg je lice registrovano",
  the bylaw "изабраном доктору медицине у тиму породичне медицине" (defined in its čl. 2 st. 1 as the
  doctor where the insured is registered); the same addressee of the proposal.
* No clause of the law lets the bylaw narrow the duty (čl. 76 st. 5–6 delegates the procedure), and
  neither text claims priority: no `yields`/`overrides`.
* Both govern together from the bylaw's entry into force (82/26, 2 September 2026, eighth day after
  publication, čl. 25); its čl. 23 keeps procedures begun earlier under 15/26. The witness is a
  procedure begun after that day. Not dated in Lean.
-/

namespace BihLaw.Findings.Bih0157CrossCheck

open BihLaw

/-- A first-instance commission assesses an insured person's temporary incapacity for work. -/
structure Situation where
  /-- the person is insured with the Fund and temporarily unable to work without interruption, and
  six months of that incapacity have not yet run out (ZZO čl. 80, Pravilnik čl. 16 st. 1) -/
  uninterruptedIncapacityBeforeSixMonths : Bool
  /-- the first-instance commission assesses the incapacity (ZZO čl. 74 st. 7 t. 2) -/
  assessedByFirstInstanceCommission : Bool
  /-- the cause of the incapacity is a medical condition connected with pregnancy -/
  pregnancyRelated : Bool
  /-- hospital treatment and/or inpatient medical rehabilitation was carried out for the person
  ("код којег је спровођено болничко лијечење и/или стационарна медицинска рехабилитација") -/
  hospitalOrInpatientRehabilitation : Bool
  deriving Repr, DecidableEq

/-- What the commission does. -/
structure Conduct where
  /-- it proposes to the chosen family doctor, before six months run out, that the doctor refer the
  insured to the pension insurer for a work-capacity assessment -/
  proposesReferral : Bool
  deriving Repr, DecidableEq

def zzoSrc (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o obaveznom zdravstvenom osiguranju",
    gazette := "Službeni glasnik Republike Srpske 93/22, 132/22, 67/26", article }

def pravSrc (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw,
    act := "Правилник о поступку утврђивања привремене спријечености за рад",
    gazette := "Službeni glasnik Republike Srpske 82/26", article }

/-- ZZO čl. 80. Conditions: an insured person in uninterrupted temporary incapacity, before six months
run out ("prije isteka šest mjeseci neprekidne privremene spriječenosti za rad"), assessed by the
first-instance commission; "osim u slučaju da je uzrok privremene spriječenosti za rad medicinsko stanje
povezano sa trudnoćom". Duty: the commission "dužna je da predloži … da osiguranika … uputi". -/
def lawDuty : Norm Situation Conduct :=
  { source := zzoSrc "čl. 80",
    scope := fun s => s.uninterruptedIncapacityBeforeSixMonths = true ∧
      s.assessedByFirstInstanceCommission = true ∧ s.pregnancyRelated = false,
    deontic := .duty fun _ c => c.proposesReferral = true }

/-- Pravilnik čl. 16 st. 1–2 (a contrario). The commission is bound only "када сматра да је то
потребно" and only for an insured "код којег је спровођено болничко лијечење и/или стационарна
медицинска рехабилитација"; st. 2 leaves out pregnancy-related causes. Read a contrario: for an
insured in uninterrupted incapacity before six months, assessed by the commission, without such
treatment, the commission may refrain from proposing. (The branch of the commission's own judgement is
not encoded; see the module comment.) -/
def bylawFreedom : Norm Situation Conduct :=
  { source := pravSrc "čl. 16 st. 1 (a contrario); čl. 16 st. 2",
    scope := fun s => s.uninterruptedIncapacityBeforeSixMonths = true ∧
      s.assessedByFirstInstanceCommission = true ∧ s.pregnancyRelated = false ∧
      s.hospitalOrInpatientRehabilitation = false,
    deontic := .permission fun _ c => c.proposesReferral = false }

/-- The witness: five months into uninterrupted incapacity, not pregnancy-related, assessed by the
first-instance commission, no hospital treatment and no inpatient rehabilitation. -/
def witness : Situation :=
  { uninterruptedIncapacityBeforeSixMonths := true, assessedByFirstInstanceCommission := true,
    pregnancyRelated := false, hospitalOrInpatientRehabilitation := false }

/-- A bylaw against its law, neither yielding: not settled either way. -/
theorem unsettled : ¬ Settled bylawFreedom lawDuty ∧ ¬ Settled lawDuty bylawFreedom :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

theorem collide : Collide bylawFreedom lawDuty witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
    ⟨⟨false⟩, rfl, by decide⟩⟩

/-- The law is the one to apply where they collide (*lex superior*). -/
theorem law_prevails : Prevails lawDuty bylawFreedom witness :=
  (superior_beats_posterior (a := lawDuty) (b := bylawFreedom) rfl (by decide)
    (fun h => h) (fun h => h) collide.2.1 collide.1).2

/-- An insured person, five months into uninterrupted temporary incapacity not caused by pregnancy,
who had no hospital treatment and no inpatient rehabilitation, is assessed by the first-instance
commission. ZZO čl. 80 binds the commission to propose the referral for a work-capacity assessment;
Pravilnik čl. 16 st. 1 binds it only for persons who had such treatment, and so (a contrario) lets it
not propose here. -/
theorem conflict : GenuineConflict bylawFreedom lawDuty :=
  ⟨witness, collide, unsettled⟩

/-- Exactly where they collide: every case the bylaw leaves free (no hospital treatment or inpatient
rehabilitation) is one the law binds. -/
theorem collide_iff (s : Situation) :
    Collide bylawFreedom lawDuty s ↔
      s.uninterruptedIncapacityBeforeSixMonths = true ∧ s.assessedByFirstInstanceCommission = true ∧
        s.pregnancyRelated = false ∧ s.hospitalOrInpatientRehabilitation = false := by
  constructor
  · intro h; exact h.1.1
  · intro ⟨h1, h2, h3, h4⟩
    exact ⟨Norm.applies_of_no_exceptions rfl ⟨h1, h2, h3, h4⟩,
      Norm.applies_of_no_exceptions rfl ⟨h1, h2, h3⟩, ⟨⟨false⟩, rfl, fun h => nomatch h⟩⟩

/-- Control: pregnancy-related incapacity is outside both, so no collision. -/
theorem no_collision_pregnancy (s : Situation) (h : s.pregnancyRelated = true) :
    ¬ Collide bylawFreedom lawDuty s := by
  intro hc
  have := hc.2.1.1.2.2
  rw [h] at this
  cases this

/-- The bylaw's duty as written, without the a contrario reading: a duty to propose for persons with
hospital treatment or inpatient rehabilitation (the commission's judgement aside). -/
def bylawDutyAsWritten : Norm Situation Conduct :=
  { source := pravSrc "čl. 16 st. 1; čl. 16 st. 2",
    scope := fun s => s.uninterruptedIncapacityBeforeSixMonths = true ∧
      s.assessedByFirstInstanceCommission = true ∧ s.pregnancyRelated = false ∧
      s.hospitalOrInpatientRehabilitation = true,
    deontic := .duty fun _ c => c.proposesReferral = true }

/-- Control: read only as a narrower duty, the bylaw never collides with the law (proposing meets
both). The conflict rests on the a contrario reading. -/
theorem no_collision_without_a_contrario (s : Situation) :
    ¬ Collide bylawDutyAsWritten lawDuty s := by
  intro ⟨_, _, h⟩
  exact h ⟨true⟩ ⟨rfl, rfl⟩

/-! ## Added after the comparison with `BihLaw.Findings.Bih0157` (MH-446)

The blind text above names a second branch of the a contrario reading ("Where the person had hospital
treatment and the commission does not consider a proposal necessary, the bylaw would collide too, but only
on the commission's determination") and does not prove it. The first module proves exactly that branch and
does not accept the branch proved above (for a person without hospital treatment it reads the rulebook as
only narrowing the law). This section, written after the comparison, encodes the rulebook's permission with
both branches, as the blind reading gives it, and proves the conflict on the branch both modules accept. -/

/-- Pravilnik čl. 16 st. 1: "када сматра да је то потребно". -/
def considersNecessary : OpenTerm Situation :=
  { term := "када сматра да је то потребно",
    source := pravSrc "čl. 16 st. 1",
    decidedBy := "the first-instance commission for the assessment of temporary incapacity for work",
    why := "the commission's own judgement; the rulebook gives no criteria" }

/-- Pravilnik čl. 16 st. 1–2 (a contrario), both branches: the commission is bound only "када сматра да
је то потребно" and only for an insured "код којег је спровођено болничко лијечење и/или стационарна
медицинска рехабилитација"; where either fails it may refrain from proposing. -/
def bylawFreedomFull : Norm Situation Conduct :=
  { source := pravSrc "čl. 16 st. 1 (a contrario); čl. 16 st. 2",
    scope := fun s => s.uninterruptedIncapacityBeforeSixMonths = true ∧
      s.assessedByFirstInstanceCommission = true ∧ s.pregnancyRelated = false ∧
      (s.hospitalOrInpatientRehabilitation = false ∨ ¬ considersNecessary.Holds s),
    deontic := .permission fun _ c => c.proposesReferral = false }

/-- The first module's witness class: a person who had hospital treatment, not pregnancy-related, assessed
by the first-instance commission before six months run out. -/
def witnessJudgement : Situation :=
  { uninterruptedIncapacityBeforeSixMonths := true, assessedByFirstInstanceCommission := true,
    pregnancyRelated := false, hospitalOrInpatientRehabilitation := true }

/-- The branch both modules accept: after hospital treatment, the commission does not consider a referral
necessary (as determined); the rulebook leaves it free not to propose, ZZO čl. 80 binds it to propose. -/
theorem conflict_judgement (h : ¬ considersNecessary.Holds witnessJudgement) :
    GenuineConflict bylawFreedomFull lawDuty :=
  ⟨witnessJudgement,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, Or.inr h⟩,
      Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, ⟨⟨false⟩, rfl, fun h => nomatch h⟩⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The blind theorem carries over to the full permission: the no-hospital branch needs no determination. -/
theorem conflict_full : GenuineConflict bylawFreedomFull lawDuty :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, Or.inl rfl⟩,
      Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, ⟨⟨false⟩, rfl, fun h => nomatch h⟩⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih0157CrossCheck
