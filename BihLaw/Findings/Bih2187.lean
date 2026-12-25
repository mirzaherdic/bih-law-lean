import BihLaw.Findings.Bih1792

/-!
# BIH-2187: a person convicted of a listed offence may not be a preschool teacher or professional associate, without a limit of time (Posavina, Zakon o predškolskom odgoju i obrazovanju čl. 50 st. 1) vs bars from a conviction last at most ten years after the punishment and never follow a fine or a suspended sentence (FBiH Krivični zakon čl. 119 st. 2, čl. 121 st. 1, čl. 117 st. 2)

Formalized in MH-1596, with the shared model of BIH-1792 (`BihLaw/Findings/Bih1792.lean`: the federal norms, Krivični zakon čl. 117–121 and 125, quoted
there, the three common questions, the priority question and the readings not taken). This module also holds what BIH-2194, 2206, 2207 and 2208 share: the kind of
offence, the shape of a bar after listed offences and its general theorems.

**The cantonal law.** Zakon o predškolskom odgoju i obrazovanju u Županiji Posavskoj, Narodne novine Županije Posavske 8/08 (4. 12. 2008), 10/16, 11/22,
6/26, in force on the eighth day after publication, 12. 12. 2008 (čl. 97).
* čl. 50 st. 1: 'Odgojitelji i stručni suradnici ne mogu biti osobe koje su pravomoćno osuđene za kazneno djelo protiv dostojanstva ličnosti i morala,
  kazneno djelo protiv braka, obitelji i mladeži, kazneno djelo protiv života i tijela te za kazneno djelo protiv Ustavom utvrđenog ustroja Županije, FBiH
  i BiH, kao ni osobe kojima je izrečena sigurnosna, ili zaštitna mjera zabrane obavljanja djelatnosti odgoja i obrazovanja.'
* čl. 50 st. 2: 'Nedostojnost za obavljanje predškolskog odgoja iz stavka (1) ovog članka u svakom pojedinačnom slučaju cijeni Upravno vijeće predškolske
  ustanove.'

**St. 2, two readings.** The text does not say what is left to the governing council.
* It judges in each case whether the convicted person is unworthy, and only then does st. 1 bar them. The word is an open term (`unworthiness`), and the
  finding is a conflict if the council finds the person unworthy: `conflict` and `conflict_after_fine`, the weaker claims and the ones the finding rests on.
* It only establishes that a case of st. 1 is there; st. 1 bars by itself ('ne mogu biti'): `conflict_if_barred_by_itself`, `conflict_after_fine_if_barred_by_itself`.

If the council's judgment made the bar something other than a legal consequence 'po sili zakona' (KZ čl. 117 st. 3), the case after prison would still
stand (`conflict_on_either_reading`), since čl. 121 st. 1 leaves only security measures and legal consequences; the case after a fine would fall.

**The list of offences is not the defect.** KZ čl. 117 st. 1 expects legal consequences for 'određena krivična djela'. The defect is the missing limit of
time and of the sanction.

**The witnesses.** After prison: grave bodily injury, KZ čl. 172 st. 2, 'kaznom zatvora od jedne do osam godina', so six years can be imposed. After a fine:
light bodily injury, čl. 173 st. 1, 'novčanom kaznom ili kaznom zatvora do jedne godine'. Neither is an offence whose conviction is never deleted (čl. 125
st. 4). The bar after a security or protective measure is not claimed.
-/

namespace BihLaw.Findings.Bih2187

open BihLaw Bih1792

/-! ## Shared: convictions by kind of offence -/

/-- The kinds of offences the cantonal lists name. -/
inductive Offence where
  /-- 'protiv dostojanstva ličnosti i morala'. -/
  | dignityAndMorals
  /-- 'protiv braka, obitelji i mladeži' (KZ chapter XX), other than the neglect or abuse of a child. -/
  | marriageFamilyYouth
  /-- 'zapuštanja i zlostavljanja djeteta ili maloljetne osobe' (KZ čl. 219, also in chapter XX). -/
  | childNeglectOrAbuse
  /-- 'neko drugo kazneno djelo protiv tjelesne zlouporabe djeteta ili maloljetne osobe'. -/
  | otherPhysicalAbuseOfChild
  /-- 'protiv života i tijela' (KZ chapter XVI). -/
  | lifeAndBody
  /-- Against the constitutional order of the Federation (KZ chapter XV). -/
  | constitutionalOrderFederation
  /-- Against the constitutional order of the canton. -/
  | constitutionalOrderCanton
  /-- Every other offence. -/
  | other
  deriving Repr, DecidableEq

/-- A convicted person who seeks a post, with the kind of offence of the conviction. -/
structure Applicant where
  person : Case
  offence : Offence
  deriving Repr

/-- A norm on convicted persons, read on applicants: the kind of offence plays no part in it. -/
def onApplicant (n : Norm Case Decision) : Norm Applicant Decision :=
  { source := n.source
    enacted := n.enacted
    scope := fun a => n.scope a.person
    exceptions := n.exceptions.map fun e => { source := e.source, holds := fun a => e.holds a.person }
    overrides := n.overrides
    yields := n.yields
    outranks := n.outranks
    deontic := match n.deontic with
      | .duty f => .duty fun a d => f a.person d
      | .permission f => .permission fun a d => f a.person d }

/-- A bar after a final conviction for a listed offence, without a limit of time. Conditions: one of the posts `ps`; a conviction (`Convicted`, which leaves
out the court admonition) for an offence of the list `os`; the conviction not deleted (KZ čl. 125 st. 7); any further condition `more` of the provision.
Compliant: not admitting the person. -/
def listedBar (src : Source) (inForce : Nat) (ps : List Post) (os : List Offence) (more : Applicant → Prop) : Norm Applicant Decision :=
  { source := src
    enacted := inForce
    scope := fun a => a.person.post ∈ ps ∧ Convicted a.person.sanction ∧ ¬ a.person.Deleted ∧ a.offence ∈ os ∧ more a
    deontic := .duty fun _ d => d = .shutOut }

/-- No further condition. -/
def noMore : Applicant → Prop := fun _ => True

/-- Given a suspended sentence, the probation over for six months. -/
def afterSuspended (p : Post) : Case :=
  { post := p, sanction := .suspended, monthsSince := some 6, deletionBlocked := false, deletedByCourt := false,
    consequenceEndedByCourt := false, securityMeasure := false, eligible := true }

/-- Six months after the probation the conviction is not deleted: čl. 125 st. 1 tač. b asks for a year. -/
theorem afterSuspended_not_deleted (p : Post) : ¬ (afterSuspended p).Deleted := by
  rintro ⟨_, t, ht, h⟩
  simp only [afterSuspended, Option.some.injEq] at ht
  subst ht
  rcases h with ⟨q, hq, hle⟩ | ⟨m, hm, _⟩
  · simp [afterSuspended, deletionPeriod] at hq
    omega
  · simp [afterSuspended] at hm

/-- Eleven years after a sentence of six years for a listed offence, the bar is in genuine conflict with čl. 121 st. 1, whether or not it is a legal
consequence. -/
theorem listed_genuine_after_prison (isConsequence : Bool) {src : Source} {inForce : Nat} {ps : List Post} {os : List Offence}
    {more : Applicant → Prop} (canton : String) (hj : src.jurisdiction = .canton canton) (p : Post) (hp : p ∈ ps) (o : Offence) (ho : o ∈ os)
    (hm : more ⟨afterPrison p, o⟩) :
    GenuineConflict (onApplicant (rehabilitationUnder ⟨isConsequence, true⟩)) (listedBar src inForce ps os more) := by
  refine ⟨⟨afterPrison p, o⟩, ⟨⟨⟨rfl, trivial, ⟨132, rfl⟩, rfl⟩, ?_⟩,
    Norm.applies_of_no_exceptions rfl ⟨hp, by simp [Convicted, afterPrison], afterPrison_not_deleted p, ho, hm⟩,
    .accept, rfl, fun h => Decision.noConfusion h⟩,
    unsettled_of_order_ne (by show Jurisdiction.fbih ≠ src.jurisdiction; rw [hj]; exact Jurisdiction.noConfusion) id id⟩
  intro e he
  simp only [onApplicant, rehabilitationUnder, List.map_cons, List.map_nil, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl
  · exact Bool.false_ne_true
  · intro h
    have := h.2.2.1 132 rfl
    omega

/-- For a person `c` without prison (a fine, a suspended sentence or a remitted punishment), convicted of a listed offence and not deleted, the bar is in
genuine conflict with čl. 117 st. 2. -/
theorem listed_genuine_without_prison {src : Source} {inForce : Nat} {ps : List Post} {os : List Offence} {more : Applicant → Prop}
    (canton : String) (hj : src.jurisdiction = .canton canton) (c : Case) (hp : c.post ∈ ps) (hs : c.sanction.NoConsequence)
    (hc : Convicted c.sanction) (hd : ¬ c.Deleted) (hsec : c.securityMeasure = false) (hel : c.eligible = true) (o : Offence) (ho : o ∈ os)
    (hm : more ⟨c, o⟩) : GenuineConflict (onApplicant noConsequence) (listedBar src inForce ps os more) := by
  refine ⟨⟨c, o⟩, ⟨⟨⟨rfl, rfl, hs, hel⟩, ?_⟩, Norm.applies_of_no_exceptions rfl ⟨hp, hc, hd, ho, hm⟩,
    .accept, rfl, fun h => Decision.noConfusion h⟩,
    unsettled_of_order_ne (by show Jurisdiction.fbih ≠ src.jurisdiction; rw [hj]; exact Jurisdiction.noConfusion) id id⟩
  intro e he
  simp only [onApplicant, noConsequence, noConsequenceUnder, List.map_cons, List.map_nil, List.mem_cons, List.not_mem_nil, or_false] at he
  subst he
  intro h
  exact Bool.false_ne_true (hsec.symm.trans h)

/-- Within ten years after prison KZ allows the bar: no collision with čl. 121 st. 1, unless a court ended the consequence. -/
theorem listed_no_collision_within_ten_years {src : Source} {inForce : Nat} {ps : List Post} {os : List Offence} {more : Applicant → Prop}
    {a : Applicant} (ht : ∀ t, a.person.monthsSince = some t → t ≤ 120) (hcourt : a.person.consequenceEndedByCourt = false) :
    ¬ Collide (onApplicant rehabilitation) (listedBar src inForce ps os more) a :=
  fun ⟨hf, hb, _⟩ => hf.2 { source := (byConsequence taken).source, holds := fun a => (byConsequence taken).holds a.person }
    (by simp [onApplicant, rehabilitation, rehabilitationUnder]) ⟨rfl, hf.1.2.1, ht, hb.1.2.2.1, hcourt⟩

/-- A conviction for an offence outside the list bars nobody. -/
theorem no_bar_outside_list {src : Source} {inForce : Nat} {ps : List Post} {os : List Offence} {more : Applicant → Prop} {a : Applicant}
    (h : a.offence ∉ os) : ¬ (listedBar src inForce ps os more).applies a :=
  fun ha => h ha.1.2.2.2.1

/-! ## Županija Posavska: preschool teachers and professional associates -/

def cantonalSource (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law, act := "Zakon o predškolskom odgoju i obrazovanju u Županiji Posavskoj",
    gazette := "Narodne novine Županije Posavske 8/08, 10/16, 11/22, 6/26", article := article }

/-- The offences of čl. 50 st. 1. -/
def listed : List Offence :=
  [.dignityAndMorals, .marriageFamilyYouth, .childNeglectOrAbuse, .lifeAndBody, .constitutionalOrderFederation, .constitutionalOrderCanton]

/-- 'Nedostojnost za obavljanje predškolskog odgoja iz stavka (1) … u svakom pojedinačnom slučaju cijeni Upravno vijeće' (čl. 50 st. 2). -/
def unworthiness : OpenTerm Applicant :=
  { term := "Nedostojnost za obavljanje predškolskog odgoja"
    source := cantonalSource "čl. 50 st. 2"
    decidedBy := "Upravno vijeće predškolske ustanove"
    why := "The council judges it in each case; the law gives no criteria besides the conviction." }

/-- Čl. 50 st. 1 with st. 2 (quoted above). Conditions: preschool teacher or professional associate; a final conviction for a listed offence; the council
finds the person unworthy. -/
def cl50 : Norm Applicant Decision :=
  listedBar (cantonalSource "čl. 50 st. 1, 2") 20081212 [.preschoolTeacherOrAssociate] listed unworthiness.Holds

/-- Čl. 50 st. 1 read as a bar by itself. Conditions: the same without the council's judgment. -/
def cl50Alone : Norm Applicant Decision :=
  listedBar (cantonalSource "čl. 50 st. 1") 20081212 [.preschoolTeacherOrAssociate] listed noMore

/-- Six years of prison for grave bodily injury, served eleven years ago. -/
def witnessPrison : Applicant := ⟨afterPrison .preschoolTeacherOrAssociate, .lifeAndBody⟩

/-- A fine for light bodily injury, paid a year ago. -/
def witnessFine : Applicant := ⟨afterFine .preschoolTeacherOrAssociate, .lifeAndBody⟩

/-- The witness in words: a person sentenced to six years of prison for grave bodily injury served the sentence eleven years ago, has no later conviction and
applies as a preschool teacher; the governing council finds them unworthy because of the conviction. It is deleted only after 15 years, so čl. 50 bars them;
under KZ čl. 119 st. 2 every ban from the conviction ended a year ago and čl. 121 st. 1 lets them acquire every right. -/
theorem conflict (h : Determined [unworthiness] witnessPrison) : GenuineConflict (onApplicant rehabilitation) cl50 :=
  listed_genuine_after_prison true "Posavski" rfl .preschoolTeacherOrAssociate (by decide) .lifeAndBody (by decide) (h _ (by simp))

/-- The same, whether or not a bar that waits for the council's judgment is a legal consequence of the conviction. -/
theorem conflict_on_either_reading (isConsequence : Bool) (h : Determined [unworthiness] witnessPrison) :
    GenuineConflict (onApplicant (rehabilitationUnder ⟨isConsequence, true⟩)) cl50 :=
  listed_genuine_after_prison isConsequence "Posavski" rfl .preschoolTeacherOrAssociate (by decide) .lifeAndBody (by decide) (h _ (by simp))

/-- The commoner case: a person fined for light bodily injury paid the fine a year ago, and the council finds them unworthy. KZ čl. 117 st. 2 lets no legal
consequence follow a fine. -/
theorem conflict_after_fine (h : Determined [unworthiness] witnessFine) : GenuineConflict (onApplicant noConsequence) cl50 :=
  listed_genuine_without_prison "Posavski" rfl (afterFine .preschoolTeacherOrAssociate) (by simp [afterFine]) trivial (by simp [Convicted, afterFine])
    (afterFine_not_deleted _) rfl rfl .lifeAndBody (by decide) (h _ (by simp))

/-- If st. 1 bars by itself, the case after prison needs no judgment of the council. -/
theorem conflict_if_barred_by_itself : GenuineConflict (onApplicant rehabilitation) cl50Alone :=
  listed_genuine_after_prison true "Posavski" rfl .preschoolTeacherOrAssociate (by decide) .lifeAndBody (by decide) trivial

/-- If st. 1 bars by itself, neither does the case after a fine. -/
theorem conflict_after_fine_if_barred_by_itself : GenuineConflict (onApplicant noConsequence) cl50Alone :=
  listed_genuine_without_prison "Posavski" rfl (afterFine .preschoolTeacherOrAssociate) (by simp [afterFine]) trivial (by simp [Convicted, afterFine])
    (afterFine_not_deleted _) rfl rfl .lifeAndBody (by decide) trivial

end BihLaw.Findings.Bih2187
