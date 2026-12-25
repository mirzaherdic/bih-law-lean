import BihLaw.Findings.Bih1792

/-!
# BIH-2178: a person sentenced to more than three months of prison for a listed offence may not be engaged by an institution of higher education, without a limit of time (BPK Zakon o visokom obrazovanju čl. 59 st. 11) vs bars from a conviction last at most ten years after the punishment (FBiH Krivični zakon čl. 119 st. 2, čl. 121 st. 1)

Formalized in MH-1600, with the shared model of BIH-1792 (`BihLaw/Findings/Bih1792.lean`), whose module holds the federal norms (Krivični zakon čl. 117,
118, 119, 120, 121 and 125, quoted there), the three common questions (legal consequence, deletion, reach of the general part), the priority question and the
readings not taken. This module adds what the four higher education findings share (BIH-2189, 2201, 2205 use it): the offences of the conviction beside the
person (`Conviction`), the shape of a bar after listed offences (`listedBar`) and its general theorems.

**The cantonal law.** Закон о високом образовању, Službene novine Bosansko-podrinjskog kantona Goražde 3/26 (19. 2. 2026), in force on the eighth day after
publication, 27. 2. 2026 (čl. 161).
* čl. 59 st. 11: 'Лице које је правоснажно осуђено на казну затвора у трајању дужем од три мјесеца за неко од кривичних дјела из става (3) овог члана не може
  се ангажовати по основу уговора о раду или неког другог уговорног односа на истој или другој високошколској установи на подручју кантона.'
* čl. 59 st. 3, the list: 'кривична дјела подмићивања и против службене и друге одговорне дужности, кривична дјела против сполне слободе и морала, кривично
  дјело изазивање националне, расне и вјерске мржње, раздора или нетрпељивости, чедоморство, тешка тјелесна повреда, ванбрачна заједница са млађим
  малољетником, одузимање дјетета или малољетника, запуштање или злостављање дјетета или малољетника, напуштање дјетета, насиље у породици, посједовање и
  омогућавање уживања опојних дрога, кривотворење исправе, посебни случајеви кривотворења исправе или за друга кривична дјела за која се може изрећи казна
  затвора већа од пет година'.
No article of the law limits the bar in time or excepts a rehabilitated person.

**What the list changes, and what it does not.** KZ čl. 117 st. 1 expects legal consequences for 'određena krivična djela', so choosing offences and a least
sentence is in order. The defect is the missing limit of time. Closing work at an institution is a consequence of the kinds KZ čl. 118 st. 2 tač. a and b name
('zabrana vršenja određenih poslova … u drugim pravnim osobama', 'zabrana sticanja određenih zvanja, poziva ili zanimanja'); on the reading that it is none,
the conflict stands all the same (`conflict_on_either_reading`), since čl. 121 st. 1 leaves only security measures and legal consequences.

Modelling choices.
* The bar asks for a sentence of prison of more than three months, so it never follows a fine, an admonition or a remitted punishment. A suspended sentence is
  a 'mjera upozorenja' in which the punishment is fixed but not carried out (KZ čl. 59, 62 st. 1); whether that person is 'осуђено на казну затвора' can be
  doubted, so it is left out, in favour of no conflict. Nothing is claimed under čl. 117 st. 2 (`no_conflict_without_prison`).
* Only taking the person on is modelled. The dismissal of st. 4 and 10 is an end of a right (KZ čl. 118 st. 1), which čl. 119 st. 2 does not limit in time.
* The witness is sentenced for grave bodily injury (KZ čl. 172 st. 2, 'kaznom zatvora od jedne do osam godina'), named by the list and deleted in the ordinary
  way; offences never deleted (čl. 125 st. 4) are `deletionBlocked`. The witness is an adult (čl. 14 st. 2 reserves special laws for the young).
-/

namespace BihLaw.Findings.Bih2178

open BihLaw Bih1792

/-! ## Bars after listed offences in the higher education laws: the shared shape -/

/-- The offences the four laws list, in groups that every list takes in or leaves out as a whole. -/
inductive OffenceKind where
  /-- 'podmićivanje' (KZ chapter XXXI, čl. 380 on). -/
  | bribery
  /-- 'protiv službene i druge odgovorne dužnosti' (KZ chapter XXXI). -/
  | officialDuty
  /-- 'protiv spolne slobode i morala', 'protiv spolnog integriteta' (KZ chapter XIX). -/
  | sexual
  /-- 'seksualno zlostavljanje i iskorištavanje djeteta' (KZ chapter XIXa). -/
  | sexualAbuseOfChild
  /-- 'teška tjelesna povreda' (KZ čl. 172, chapter XVI). -/
  | graveBodilyInjury
  /-- 'čedomorstvo' (KZ chapter XVI). -/
  | infanticide
  /-- Every other offence against life and body (KZ chapter XVI). -/
  | otherLifeAndBody
  /-- 'protiv slobode i prava čovjeka i građanina' (KZ chapter XVII). -/
  | freedomAndRights
  /-- The family offences BPK and TK čl. 59 st. 3 name: living with a younger minor, taking, neglecting, abusing or leaving a child, violence in the
  family (KZ chapter XX). -/
  | namedFamilyOffence
  /-- Every other offence against marriage, family and youth (KZ chapter XX). -/
  | otherFamilyOffence
  /-- 'izazivanje nacionalne, rasne i vjerske mržnje, razdora ili netrpeljivosti'. -/
  | incitingHatred
  /-- 'posjedovanje i omogućavanje uživanja opojnih droga'. -/
  | drugs
  /-- 'krivotvorenje isprave', 'posebni slučajevi krivotvorenja isprave'. -/
  | forgery
  | other
  deriving Repr, DecidableEq

/-- An offence with the highest prison the law lays down for it, in months. -/
structure Offence where
  kind : OffenceKind
  maxMonths : Nat
  deriving Repr, DecidableEq

/-- A convicted person with the offences of the conviction. -/
structure Conviction where
  person : Case
  offences : List Offence
  deriving Repr

/-- A norm on convicted persons, read on convictions: the offences play no part in it. The federal norms are used so. -/
def onConviction (n : Norm Case Decision) : Norm Conviction Decision :=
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

/-- A bar without a limit of time after listed offences. Conditions: one of the posts `ps`; a sanction the provision `covers`; offences that are `listed`;
the conviction not deleted (KZ čl. 125 st. 7). Compliant: not admitting the person. -/
def listedBar (src : Source) (inForce : Nat) (ps : List Post) (covers : Sanction → Prop) (listed : List Offence → Prop) :
    Norm Conviction Decision :=
  { source := src
    enacted := inForce
    scope := fun a => a.person.post ∈ ps ∧ covers a.person.sanction ∧ listed a.offences ∧ ¬ a.person.Deleted
    deontic := .duty fun _ d => d = .shutOut }

section Shared

variable {src : Source} {inForce : Nat} {ps : List Post} {covers : Sanction → Prop} {listed : List Offence → Prop}

/-- Eleven years after a sentence of six years for listed offences, such a bar is in genuine conflict with KZ čl. 121 st. 1, whether or not it is a legal
consequence of the conviction. -/
theorem listed_after_prison (isConsequence : Bool) (canton : String) (hj : src.jurisdiction = .canton canton) (p : Post)
    (hp : p ∈ ps) (hc : covers (.prison 72)) (os : List Offence) (ho : listed os) :
    GenuineConflict (onConviction (rehabilitationUnder ⟨isConsequence, true⟩)) (listedBar src inForce ps covers listed) := by
  refine ⟨⟨afterPrison p, os⟩, ⟨⟨⟨rfl, trivial, ⟨132, rfl⟩, rfl⟩, ?_⟩,
    Norm.applies_of_no_exceptions rfl ⟨hp, hc, ho, afterPrison_not_deleted p⟩, .accept, rfl, fun h => Decision.noConfusion h⟩,
    unsettled_of_order_ne (by show Jurisdiction.fbih ≠ src.jurisdiction; rw [hj]; exact Jurisdiction.noConfusion) id id⟩
  intro e he
  simp only [onConviction, rehabilitationUnder, List.map_cons, List.map_nil, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl
  · exact Bool.false_ne_true
  · intro h
    have := h.2.2.1 132 rfl
    omega

/-- For a person `c` whose sanction can have no legal consequence, such a bar is in genuine conflict with KZ čl. 117 st. 2. -/
theorem listed_without_prison (canton : String) (hj : src.jurisdiction = .canton canton) (c : Case) (hp : c.post ∈ ps)
    (hs : c.sanction.NoConsequence) (hc : covers c.sanction) (hd : ¬ c.Deleted) (hsec : c.securityMeasure = false)
    (hel : c.eligible = true) (os : List Offence) (ho : listed os) :
    GenuineConflict (onConviction noConsequence) (listedBar src inForce ps covers listed) := by
  refine ⟨⟨c, os⟩, ⟨⟨⟨rfl, rfl, hs, hel⟩, ?_⟩, Norm.applies_of_no_exceptions rfl ⟨hp, hc, ho, hd⟩, .accept, rfl,
    fun h => Decision.noConfusion h⟩,
    unsettled_of_order_ne (by show Jurisdiction.fbih ≠ src.jurisdiction; rw [hj]; exact Jurisdiction.noConfusion) id id⟩
  intro e he
  simp only [onConviction, noConsequence, noConsequenceUnder, List.map_cons, List.map_nil, List.mem_cons, List.not_mem_nil, or_false] at he
  subst he
  exact fun h => Bool.false_ne_true (hsec.symm.trans h)

/-- A bar that asks for a sentence of prison collides in no case with KZ čl. 117 st. 2. -/
theorem listed_no_conflict_without_prison (h : ∀ s, covers s → s.IsPrison) :
    ¬ GenuineConflict (onConviction noConsequence) (listedBar src inForce ps covers listed) := by
  rintro ⟨a, ⟨hf, hb, _⟩, _⟩
  have h1 : a.person.sanction.NoConsequence := hf.1.2.2.1
  have h2 : a.person.sanction.IsPrison := h _ hb.1.2.1
  cases hs : a.person.sanction <;> simp_all [Sanction.NoConsequence, Sanction.IsPrison]

/-- Within ten years after prison KZ allows the bar: no collision with čl. 121 st. 1, unless a court ended the consequence. -/
theorem listed_no_collision_within_ten_years {a : Conviction} (ht : ∀ t, a.person.monthsSince = some t → t ≤ 120)
    (hcourt : a.person.consequenceEndedByCourt = false) :
    ¬ Collide (onConviction rehabilitation) (listedBar src inForce ps covers listed) a :=
  fun ⟨hf, hb, _⟩ => hf.2 { source := (byConsequence taken).source, holds := fun a => (byConsequence taken).holds a.person }
    (by simp [onConviction, rehabilitation, rehabilitationUnder]) ⟨rfl, hf.1.2.1, ht, hb.1.2.2.2, hcourt⟩

/-- Offences outside the list bring no bar. -/
theorem no_bar_outside_list {a : Conviction} (h : ¬ listed a.offences) : ¬ (listedBar src inForce ps covers listed).applies a :=
  fun ha => h ha.1.2.2.1

end Shared

/-- KZ čl. 172 st. 2: 'kaznom zatvora od jedne do osam godina'. -/
def graveInjury : Offence := ⟨.graveBodilyInjury, 96⟩

/-! ## The bar of čl. 59, in the same words in Bosansko-podrinjski and Tuzlanski kanton -/

/-- 'na kaznu zatvora u trajanju dužem od tri mjeseca'. -/
def MoreThanThreeMonths : Sanction → Prop
  | .prison m => 3 < m
  | .longTermPrison => True
  | _ => False

theorem MoreThanThreeMonths.isPrison : ∀ s, MoreThanThreeMonths s → s.IsPrison
  | .prison _, _ | .longTermPrison, _ => trivial

/-- One of the offences of čl. 59 st. 3: a named one, or another for which prison of more than five years can be imposed. -/
def InCl59 (o : Offence) : Prop :=
  o.kind ∈ [OffenceKind.bribery, .officialDuty, .sexual, .graveBodilyInjury, .infanticide, .namedFamilyOffence, .incitingHatred, .drugs, .forgery] ∨
    60 < o.maxMonths

/-- 'za neko od krivičnih djela iz stava (3)'. -/
def ListedCl59 (os : List Offence) : Prop := ∃ o ∈ os, InCl59 o

theorem graveInjury_listed : ListedCl59 [graveInjury] := ⟨graveInjury, by simp, Or.inl (by decide)⟩

/-! ## Bosansko-podrinjski kanton -/

/-- BPK čl. 59 st. 11 (quoted above). Conditions: engagement under an employment or other contract by an institution of higher education in the canton;
sentenced to prison of more than three months; for an offence of st. 3. -/
def cantonal : Norm Conviction Decision :=
  listedBar
    { jurisdiction := .canton "Bosansko-podrinjski", rank := .law, act := "Закон о високом образовању",
      gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 3/26", article := "čl. 59 st. 11" }
    20260227 [.higherEducationWork] MoreThanThreeMonths ListedCl59

/-- The witness in words: a person sentenced to six years of prison for grave bodily injury served the sentence eleven years ago, has no later conviction,
meets every other condition and is to be engaged by a university in the canton. The conviction is deleted only after 15 years, so čl. 59 st. 11 bars them;
under KZ čl. 119 st. 2 every ban from the conviction ended a year ago and čl. 121 st. 1 lets them acquire every right. -/
theorem conflict : GenuineConflict (onConviction rehabilitation) cantonal :=
  listed_after_prison true "Bosansko-podrinjski" rfl .higherEducationWork (by decide) (by simp [MoreThanThreeMonths]) _ graveInjury_listed

/-- The same whether or not the bar is a legal consequence of the conviction. -/
theorem conflict_on_either_reading (isConsequence : Bool) :
    GenuineConflict (onConviction (rehabilitationUnder ⟨isConsequence, true⟩)) cantonal :=
  listed_after_prison isConsequence "Bosansko-podrinjski" rfl .higherEducationWork (by decide) (by simp [MoreThanThreeMonths]) _ graveInjury_listed

/-- Nothing collides with KZ čl. 117 st. 2: the bar never follows a sanction other than prison. -/
theorem no_conflict_without_prison : ¬ GenuineConflict (onConviction noConsequence) cantonal :=
  listed_no_conflict_without_prison MoreThanThreeMonths.isPrison

end BihLaw.Findings.Bih2178
