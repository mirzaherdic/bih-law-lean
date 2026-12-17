import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0157: the proposal to refer for a work-capacity assessment only 'when the commission considers it necessary' and only after hospital treatment or inpatient rehabilitation (rulebook čl. 16 st. 1) vs an unconditional duty, pregnancy aside (ZZO čl. 80)

Zakon o obaveznom zdravstvenom osiguranju (RS; Službeni glasnik Republike Srpske 93/22, 132/22, 67/26; not an
official consolidated text, the corpus's consolidation; čl. 80 the 93/22 text, changed by neither amending law) and
the Правилник о поступку утврђивања привремене спријечености за рад (Službeni glasnik Republike Srpske 82/26),
adopted by the Fund's Management Board with the Minister's consent under ZZO čl. 76 st. 5 (its preamble, which cites
the law as '93/22, 132/22 и 67/26'). Formalized in MH-443.

The law. Incapacity lasting continuously more than 30 days is established, from day 31, by the Fund through the
first-instance commissions (čl. 74 st. 2, st. 7 tač. 2). 'Prvostepena komisija za ocjenu privremene spriječenosti za
rad dužna je da predloži doktoru medicine specijalisti porodične medicine kod kojeg je lice registrovano da
osiguranika prije isteka šest mjeseci neprekidne privremene spriječenosti za rad, osim u slučaju da je uzrok
privremene spriječenosti za rad medicinsko stanje povezano sa trudnoćom, uputi da sa potrebnom medicinskom
dokumentacijom podnese zahtjev nadležnoj ustanovi za penzijsko i invalidsko osiguranje radi ocjene radne sposobnosti
…' (čl. 80).

The rulebook. 'Првостепена комисија, када сматра да је то потребно, дужна је да предложи изабраном доктору медицине у
тиму породичне медицине да осигураника код којег је спровођено болничко лијечење и/или стационарна медицинска
рехабилитација, прије истека шест мјесеци непрекидне привремене спријечености за рад, упути да … поднесе захтјев
надлежној установи за пензијско и инвалидско осигурање ради оцјене радне способности …' (čl. 16 st. 1); 'Одредба
става 1. овог члана не односи се на осигуранике код којих је узрок привремене спријечености за рад медицинско стање
повезано са трудноћом' (st. 2).

Modelling choices.
* Situation: an insured person whose continuous incapacity the first-instance commission establishes (beyond 30
  days) and which has not yet reached six months; whether its cause is a pregnancy-related condition; whether the
  person had hospital treatment and/or inpatient medical rehabilitation.
* Conduct: whether the commission proposes the referral to the family doctor.
* The rulebook's 'када сматра да је то потребно' makes the duty depend on the commission's own judgement: read *a
  contrario*, where the commission does not consider the referral necessary, the rulebook leaves it free not to
  propose. That is a permission and a reading, put in the citation. Whether the commission considers it necessary is
  an `OpenTerm` the commission decides; the collision takes its negation in the witness as a hypothesis.
* The person with no hospital treatment, for whom the rulebook sets no duty at all, is left out: there the rulebook
  only narrows the law (no permission is written), which is weaker than the case modelled.
* No priority clause: čl. 76 st. 5–6 empower the rulebook to set the procedure, not who must be referred; the law's
  only exception is pregnancy, and neither text yields to the other.
-/

namespace BihLaw.Findings.Bih0157

/-- An insured person in continuous temporary incapacity for work, as the first-instance commission sees the case
before six months have run. -/
structure Case where
  /-- The incapacity lasts continuously more than 30 days and the first-instance commission establishes it (ZZO
  čl. 74 st. 2, st. 7 tač. 2; rulebook čl. 2 st. 2). -/
  beforeCommission : Bool
  /-- Six months of continuous incapacity have not yet run ('prije isteka šest mjeseci'). -/
  beforeSixMonths : Bool
  /-- The cause of the incapacity is a pregnancy-related condition. -/
  pregnancyRelated : Bool
  /-- Hospital treatment and/or inpatient medical rehabilitation was carried out (rulebook čl. 16 st. 1). -/
  hospitalOrInpatientRehab : Bool
  deriving Repr

def zzoSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o obaveznom zdravstvenom osiguranju",
    gazette := "Službeni glasnik Republike Srpske 93/22, 132/22, 67/26", article }

def rulebookSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw, act := "Правилник о поступку утврђивања привремене спријечености за рад",
    gazette := "Službeni glasnik Republike Srpske 82/26", article }

/-- Rulebook čl. 16 st. 1: 'када сматра да је то потребно'. -/
def considersNecessary : OpenTerm Case :=
  { term := "када сматра да је то потребно"
    source := rulebookSource "čl. 16 st. 1"
    decidedBy := "the first-instance commission for the assessment of temporary incapacity for work"
    why := "the commission's own medical judgement; the rulebook gives no criteria" }

/-- ZZO čl. 80: "Prvostepena komisija za ocjenu privremene spriječenosti za rad dužna je da predloži doktoru
medicine specijalisti porodične medicine kod kojeg je lice registrovano da osiguranika prije isteka šest mjeseci
neprekidne privremene spriječenosti za rad, osim u slučaju da je uzrok privremene spriječenosti za rad medicinsko
stanje povezano sa trudnoćom, uputi da … podnese zahtjev nadležnoj ustanovi za penzijsko i invalidsko osiguranje
radi ocjene radne sposobnosti …".

Conditions encoded: continuous incapacity before the commission (čl. 74 st. 2), six months not yet run, the cause
not a pregnancy-related condition. Compliant: the commission proposes the referral. -/
def lawMustPropose : Norm Case Bool :=
  { source := zzoSource "čl. 80"
    scope := fun c => c.beforeCommission = true ∧ c.beforeSixMonths = true ∧ c.pregnancyRelated = false
    deontic := .duty fun _ proposes => proposes = true }

/-- Rulebook čl. 16 st. 1, read *a contrario*: "Првостепена комисија, када сматра да је то потребно, дужна је да
предложи изабраном доктору медицине у тиму породичне медицине да осигураника код којег је спровођено болничко
лијечење и/или стационарна медицинска рехабилитација, прије истека шест мјесеци непрекидне привремене
спријечености за рад, упути …", with st. 2 ("… не односи се на осигуранике код којих је узрок привремене
спријечености за рад медицинско стање повезано са трудноћом.").

Conditions encoded: continuous incapacity before the commission, six months not yet run, hospital treatment and/or
inpatient rehabilitation carried out, the cause not a pregnancy-related condition (st. 2), and the commission does
not consider the referral necessary. Allows: not proposing. -/
def rulebookMayOmit : Norm Case Bool :=
  { source := rulebookSource "čl. 16 st. 1 (a contrario), st. 2"
    scope := fun c => c.beforeCommission = true ∧ c.beforeSixMonths = true ∧ c.hospitalOrInpatientRehab = true ∧
      c.pregnancyRelated = false ∧ ¬ considersNecessary.Holds c
    deontic := .permission fun _ proposes => proposes = false }

/-- Witness: a worker continuously incapacitated for five and a half months after a hospital stay for a spinal
operation (not pregnancy-related), whose incapacity the first-instance commission keeps extending; the commission
does not consider a referral for a work-capacity assessment necessary. -/
def witness : Case :=
  { beforeCommission := true, beforeSixMonths := true, pregnancyRelated := false, hospitalOrInpatientRehab := true }

theorem collide (h : ¬ considersNecessary.Holds witness) : Collide rulebookMayOmit lawMustPropose witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, h⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
    false, rfl, fun hp => Bool.noConfusion hp⟩

/-- Where the commission considers the referral necessary, the rulebook's duty matches the law's and nothing
collides; neither act asks anything in a pregnancy-related case. -/
theorem no_collision_if_necessary (c : Case) (h : considersNecessary.Holds c) :
    ¬ Collide rulebookMayOmit lawMustPropose c :=
  fun ⟨⟨⟨_, _, _, _, hn⟩, _⟩, _⟩ => hn h

/-- The witness in words: the first-instance commission handles a worker in continuous incapacity for five and a
half months after a hospital stay, not pregnancy-related, and does not consider a referral necessary. ZZO čl. 80
obliges it to propose that the family doctor refer the worker to the pension and disability insurance institution
before six months run out; rulebook čl. 16 st. 1 obliges it only when it considers that necessary, and so leaves it
free not to propose. Not proposing honours the rulebook and breaks the law. The rulebook is a bylaw of the law,
neither yields to the other, and specialis and posterior do not reach across ranks: the collision is genuine (if the
commission does not consider the referral necessary). -/
theorem conflict (h : ¬ considersNecessary.Holds witness) : GenuineConflict rulebookMayOmit lawMustPropose :=
  ⟨witness, collide h, unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- *Lex superior* decides which to apply: the law over the rulebook, wherever both govern. -/
theorem law_prevails (c : Case) (ha : lawMustPropose.applies c) (hb : rulebookMayOmit.applies c) :
    Prevails lawMustPropose rulebookMayOmit c :=
  (superior_beats_posterior (a := lawMustPropose) (b := rulebookMayOmit) rfl (by decide)
    (fun h => h) (fun h => h) ha hb).2

end BihLaw.Findings.Bih0157
