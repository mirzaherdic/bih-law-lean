import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1251: who adopts the programme of adult education run by a secondary vocational school in Kanton 10: the organiser with the Ministry's prior consent (Zakon o obrazovanju odraslih čl. 10 st. 5–6) vs the competent minister (state Okvirni zakon o srednjem stručnom obrazovanju i obuci čl. 21 st. 1)

Formalized in MH-965; twin of BIH-1039 (Bosansko-podrinjski) and BIH-1152 (Hercegovačko-neretvanski).

* Cantonal law ("ADU", 1/17) čl. 10 st. 5: 'Programe iz stavka (2) ovoga članka, donosiorganizator za obrazovanje odraslih uz
  prethodnu suglasnost Ministarstva.' ('donosiorganizator' is a slip for 'donosi organizator'). St. 6: 'Programe iz stavka (3) ovog
  članka donosi organizator obrazovanja uz prethodnu suglasnost Ministarstva.' St. 2 lists the formal programmes (tač. e: 'programi
  prekvalifikacije'), st. 3 the non-formal ones. Čl. 9 st. 1: secondary schools may be organisers.
* Framework law (Službeni glasnik BiH 63/08) čl. 21 st. 1: 'Škole mogu organizirati obuku odraslih u okviru svojih registriranih
  djelatnosti, uz saglasnost nadležnih obrazovnih vlasti. Nadležni ministar donosi nastavni plan i program za obrazovanje i obuku
  odraslih.' 'Škole' are the secondary vocational schools of čl. 2 tač. b.

**Situation and conduct.** A programme has to be adopted. The conduct is who adopts it and whether the Ministry consented before.
An adoption is the act of one body ('donosi'). **Consent is not adoption**: ADU itself keeps the two apart, naming the organiser as
the one who adopts and the Ministry as the one who consents, and so does the framework law, whose čl. 21 st. 1 asks for the
authorities' consent to the training and has the minister adopt its curriculum. That the Ministry can refuse, and so has the
decisive word, does not make the minister the author. If consent did count as adoption nothing would collide
(`apart_if_consent_is_adoption`); that reading is not taken.

**One document.** 'Program' and 'nastavni plan i program' are read as one: ADU čl. 14 has the programme fix the subjects and
teaching content, duration by subject, forms and conditions of teaching, what framework čl. 8 st. 4 asks of the curriculum. ADU čl. 6
st. 2 speaks of 'nastavnim planovima i programima' of formal adult education too.

**The reach of framework čl. 21 st. 1 is a parameter** (`Reach`), as in the twins: all vocational training a vocational school runs for adults,
or only programmes that lead to a qualification. Here the result does not depend on it: ADU has the organiser adopt the formal
programmes too, and retraining leads to a certificate or diploma (ADU čl. 22 st. 5). `conflict` holds on either reach; on the narrow
one a course without a qualification is left to the canton (`apart_on_narrow_reach`).

**Not encoded.** ADU čl. 11: pilot programmes are introduced on a proposal and with the Ministry's consent; it does not say who
adopts them, so they are outside both paragraphs (`ProgrammeKind.pilot`). Framework čl. 4 st. 3 leaves the authorities the conditions
of adult training, not who adopts the curriculum. The canton's Zakon o srednjem školstvu čl. 45 st. 3, left standing by the misnumbered
repeal in ADU čl. 41, has the Ministry prescribe the curricula for a school degree and the institution adopt the others, retraining
among them, with the Ministry's consent; for the witness it says what ADU says.

**Priority and binding force.** Different legal orders and no clause giving way, so nothing settles the pair. Framework čl. 24 orders
the cantons to align their laws. Whether the State could bind the cantons in education is a constitutional question not decided here.
-/

namespace BihLaw.Findings.Bih1251

inductive ProgrammeKind where
  /-- ADU čl. 10 st. 2. -/
  | formal
  /-- ADU čl. 10 st. 3. -/
  | nonFormal
  /-- ADU čl. 11, 'ogledni program'. -/
  | pilot
  deriving DecidableEq, Repr

/-- A programme of adult education in the canton that has to be adopted. -/
structure Programme where
  /-- The organiser is a secondary vocational school (framework čl. 2 tač. b), acting within its registered activity and with the
  authorities' consent (framework čl. 21 st. 1). -/
  byVocationalSchool : Bool
  /-- Vocational education or training, the framework law's subject (its čl. 1, čl. 2 tač. a), not primary or higher education and not a
  language or hobby course (added after the cross-check, MH-1261, as in BIH-1152). -/
  vocational : Bool
  kind : ProgrammeKind
  /-- It leads to a qualification. -/
  givesQualification : Bool
  deriving Repr

/-- The body that adopts the programme. -/
inductive Adopter where
  | organiser
  | minister
  deriving DecidableEq, Repr

structure Adoption where
  adopter : Adopter
  /-- 'uz prethodnu suglasnost Ministarstva'. -/
  priorConsent : Bool
  deriving DecidableEq, Repr

/-- Two readings of 'obrazovanje i obuku odraslih' in framework čl. 21 st. 1. -/
inductive Reach where
  | allTraining
  | qualificationsOnly
  deriving DecidableEq, Repr

def Reach.covers : Reach → Programme → Prop
  | .allTraining, _ => True
  | .qualificationsOnly, p => p.givesQualification = true

/-- ADU čl. 10 st. 5 and 6 (quoted above): the same rule for the formal and the non-formal programmes. Compliant: the organiser adopts
the programme, with the Ministry's prior consent. -/
def organiserAdopts : Norm Programme Adoption :=
  { source :=
      { jurisdiction := .canton "10", rank := .law, act := "Zakon o obrazovanju odraslih",
        gazette := "Narodne novine Hercegbosanske županije 1/17", article := "čl. 10 st. 5" }
    scope := fun p => p.kind = .formal ∨ p.kind = .nonFormal
    deontic := .duty fun _ a => a.adopter = .organiser ∧ a.priorConsent = true }

/-- Framework čl. 21 st. 1, second sentence (quoted above). Conditions: vocational training a vocational school organises for
adults, within the reach `r`. Compliant: the minister adopts the programme. -/
def ministerAdopts (r : Reach) : Norm Programme Adoption :=
  { source :=
      { jurisdiction := .state, rank := .law,
        act := "Okvirni zakon o srednjem stručnom obrazovanju i obuci u Bosni i Hercegovini",
        gazette := "Službeni glasnik BiH 63/08", article := "čl. 21 st. 1" }
    scope := fun p => p.byVocationalSchool = true ∧ p.vocational = true ∧ r.covers p
    deontic := .duty fun _ a => a.adopter = .minister }

theorem genuine_of (r : Reach) (p : Programme) (hv : p.byVocationalSchool = true)
    (hs : p.vocational = true) (hk : p.kind = .formal ∨ p.kind = .nonFormal) (hr : r.covers p) :
    GenuineConflictAt organiserAdopts (ministerAdopts r) p :=
  ⟨⟨Norm.applies_of_no_exceptions rfl hk, Norm.applies_of_no_exceptions rfl ⟨hv, hs, hr⟩,
    fun _ ⟨h1, h2⟩ => Adopter.noConfusion (h1.1.symm.trans h2)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- A secondary vocational school in Livno runs a retraining programme for adults (ADU čl. 10 st. 2 tač. e). -/
def retraining : Programme := { byVocationalSchool := true, vocational := true, kind := .formal, givesQualification := true }

/-- The witness is a formal programme (ADU čl. 10 st. 5: the school adopts it) that a vocational school runs for adults and that leads to
a qualification (framework čl. 21 st. 1 on either reach: the minister adopts it). No adoption honours both. -/
theorem conflict (r : Reach) : GenuineConflict organiserAdopts (ministerAdopts r) :=
  ⟨retraining, genuine_of r retraining rfl rfl (Or.inl rfl) (by cases r <;> first | trivial | rfl)⟩

/-- On the wide reach the conflict holds for every non-formal vocational course of a vocational school too (st. 6), the case of the twins. -/
theorem conflict_non_formal (p : Programme) (hv : p.byVocationalSchool = true) (hs : p.vocational = true)
    (hk : p.kind = .nonFormal) :
    GenuineConflictAt organiserAdopts (ministerAdopts .allTraining) p :=
  genuine_of .allTraining p hv hs (Or.inr hk) trivial

/-- On the narrow reach a course without a qualification is under the cantonal rule alone. -/
theorem apart_on_narrow_reach (p : Programme) (h : p.givesQualification = false) :
    ¬ Collide organiserAdopts (ministerAdopts .qualificationsOnly) p :=
  fun ⟨_, hb, _⟩ => Bool.noConfusion (h.symm.trans hb.1.2.2)

/-- Control: other organisers are not addressees of the framework law. -/
theorem apart_for_other_organisers (r : Reach) (p : Programme) (h : p.byVocationalSchool = false) :
    ¬ Collide organiserAdopts (ministerAdopts r) p :=
  fun ⟨_, hb, _⟩ => Bool.noConfusion (h.symm.trans hb.1.1)

/-- Control: a programme that is not vocational is outside the framework law. -/
theorem apart_for_other_programmes (r : Reach) (p : Programme) (h : p.vocational = false) :
    ¬ Collide organiserAdopts (ministerAdopts r) p :=
  fun ⟨_, hb, _⟩ => Bool.noConfusion (h.symm.trans hb.1.2.1)

/-- The reading not taken: the Ministry's prior consent is itself the minister's adoption. -/
def ministerConsents (r : Reach) : Norm Programme Adoption :=
  { ministerAdopts r with deontic := .duty fun _ a => a.adopter = .minister ∨ a.priorConsent = true }

theorem apart_if_consent_is_adoption (r : Reach) (p : Programme) : ¬ Collide organiserAdopts (ministerConsents r) p :=
  fun ⟨_, _, h⟩ => h ⟨.organiser, true⟩ ⟨⟨rfl, rfl⟩, Or.inr rfl⟩

end BihLaw.Findings.Bih1251
