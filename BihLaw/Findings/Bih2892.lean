import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2892: the parent of a child under 14 who quarrels in public: 200 to 800 KM (ŽZH čl. 13 tač. c) vs the fine for the child's own offence, 50 KM (FBiH Zakon o prekršajima čl. 40 st. 7)

Formalized in MH-2033.

**The cantonal law** ("ŽZH"): Zakon o javnom redu i miru, Narodne novine Županije Zapadnohercegovačke 4/09, in force 26. 3. 2009; no amendment found.
* čl. 9: 'Novčanom kaznom u iznosu od 50,00 KM kaznit će se za prekršaj: a) tko na javnom mjestu remeti javni red i mir svađom, vikom, nepristojnim ili
  drskim ponašanjem'. A fixed fine (ZP čl. 22 st. 1).
* čl. 13: 'Novčanom kaznom u iznosu od 200,00 do 800,00 KM kaznit će se za prekršaj: … c) roditelj ili staratelj maloljetnika ili štićenika koji je počinio
  prekršaj protiv javnog reda i mira propisan ovim Zakonom, ako je izvršenje prekršaja posljedica njihovog propuštanja dužne skrbi o maloljetniku ili
  štićeniku.' It does not ask that the parent was able to supervise, nor name the adoptive parent; the witness turns on neither.

**The federal law** ("ZP"): Zakon o prekršajima, Službene novine Federacije BiH 63/14, 19/25, in force 14. 8. 2014 (19/25 left čl. 40 and 113 alone).
* čl. 40 st. 7: 'Kada je maloljetnik koji nije navršio 14 godina počinio prekršaj zbog propuštanja dužnog nadzora roditelja, usvojitelja, odnosno
  staratelja, a ove osobe su bile u mogućnosti da takav nadzor vrše, roditelj, usvojitelj ili staratelj maloljetnika bit će kažnjen za prekršaj kao da
  ga je sam učinio.'
* čl. 40 st. 8 lets a law fine the parent of a minor from 14 to 18.
* čl. 19: in mitigating circumstances the fine may go below the least one laid down, not below the least of its kind (30 KM, čl. 22 st. 4).
* čl. 113 st. 2: 'U slučaju da su drugi zakoni u Federaciji u suprotnosti sa ovim zakonom primjenjivat će se ovaj zakon.'

**One misdemeanour or two (ZP čl. 24).** Read here as one. Both provisions punish the same person for the same omission with the same consequence,
the child's offence; neither describes a fact or a harm the other leaves out in the witness. ZP čl. 40 st. 7 lays down no fine of its own: it sends to
the canton's fine for the child's offence, so čl. 12 st. 3 (each body fines breaches of its own rules) does not give two fines either. This is an
inference: `no_collision_if_two` proves that nothing collides if the neglect and the child's offence attributed to the parent are two misdemeanours.

**'Maloljetnik'.** Read as everyone under 18, the child under 14 included, as in ZP čl. 40 itself ('maloljetnik koji nije navršio 14 godina').
Čl. 13 tač. a uses 'maloljetnika' for the 'djeteta ili mlađeg maloljetnika' it has just named, which speaks for that reading. `no_collision_if_older_minors_only` proves the other reading: with the item kept to minors from 14 to 18, whom ZP čl. 40 st. 8 leaves to such
laws, nothing collides.

**Priority.** Two legal orders: neither the later nor the special law prevails and no cantonal clause yields. ZP čl. 113 st. 2 (`overrides`) has effect
in the framework only within one order; a cantonal law contrary to the ZP stays a finding (`docs/method/conflicts--fines-and-penalties.md`).

**Left out.** A reprimand (ZP čl. 27) in place of a fine needs circumstances that greatly lessen responsibility; the witness has none. A conditional
sentence (čl. 25) still fixes the fine.
-/

namespace BihLaw.Findings.Bih2892

/-- Who had to look after the child. -/
inductive Carer where
  | parent
  | adopter
  | guardian
  deriving Repr, DecidableEq

/-- What the child's offence follows from, on the carer's side. -/
inductive Failure where
  | none
  /-- 'propuštanje dužnog nadzora' (ZP); also a failure of due care. -/
  | supervision
  /-- A failure of due care ('dužna skrb') that is not one of supervision. -/
  | otherCare
  deriving Repr, DecidableEq

/-- The provision that fines the minor's offence. -/
inductive Offence where
  /-- Čl. 9; item a) is a quarrel, shouting, indecent or insolent conduct. -/
  | cl9
  /-- Čl. 10. -/
  | cl10
  /-- Čl. 11. -/
  | cl11
  /-- Čl. 12. -/
  | cl12
  deriving Repr, DecidableEq

/-- The least fine laid down for the offence, in KM. -/
def Offence.least : Offence → Nat
  | .cl9 => 50
  | .cl10 => 300
  | .cl11 => 400
  | .cl12 => 700

/-- The greatest fine laid down for the offence, in KM. -/
def Offence.most : Offence → Nat
  | .cl9 => 50
  | .cl10 => 600
  | .cl11 => 800
  | .cl12 => 1500

/-- A misdemeanour court (or authorised body) dealing with the carer of a minor who committed an offence of the ŽZH. -/
structure Situation where
  carer : Carer
  /-- The minor's age when the offence was committed. -/
  age : Nat
  /-- A ward ('štićenik'), who may be of age. -/
  ward : Bool
  /-- The minor's offence, by the provision that fines it. -/
  offence : Offence
  /-- The failure the offence is a consequence of. -/
  failure : Failure
  /-- 'u mogućnosti da takav nadzor vrši'. -/
  couldSupervise : Bool
  /-- The carer is at fault, negligence being enough (ZP čl. 2 st. 2, 5). -/
  atFault : Bool
  /-- The conditions of ZP čl. 19 for a milder fine are met. -/
  mitigated : Bool
  deriving Repr

/-- A fine in KM within a band; with mitigation (ZP čl. 19) also below it, from 30 KM. -/
def Within (lo hi : Nat) (mitigated : Bool) (fine : Nat) : Prop :=
  (lo ≤ fine ∧ fine ≤ hi) ∨ (mitigated = true ∧ 30 ≤ fine ∧ fine ≤ hi)

def cantonalSource (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o javnom redu i miru",
    gazette := "Narodne novine Županije Zapadnohercegovačke 4/09", article := article }

def federalSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o prekršajima",
    gazette := "Službene novine Federacije BiH 63/14, 19/25", article := article }

/-- ŽZH čl. 13 tač. c (quoted above). Conditions: a parent or guardian, a minor or a ward, whose offence follows from a failure of due care, and fault.
Compliant: a fine of 200 to 800 KM. -/
def parentFine : Norm Situation Nat :=
  { source := cantonalSource "čl. 13 st. 1 tač. c"
    enacted := 20090326
    scope := fun s => (s.carer = .parent ∨ s.carer = .guardian) ∧ (s.age < 18 ∨ s.ward = true) ∧ s.failure ≠ .none ∧ s.atFault = true
    deontic := .duty fun s fine => Within 200 800 s.mitigated fine }

/-- ZP čl. 113 st. 2: the ZP applies where other laws in the Federation are contrary to it. -/
def clause (src : Source) : Prop :=
  src.rank = .law ∧ (src.jurisdiction = .fbih ∨ ∃ n, src.jurisdiction = .canton n) ∧ src.act ≠ "Zakon o prekršajima"

/-- ZP čl. 40 st. 7 (quoted above). Conditions: the minor was under 14, the offence follows from a failure of due supervision, the carer could supervise
and is at fault. Compliant: the fine laid down for the offence the child committed ('kao da ga je sam učinio'). -/
def asIfOwn : Norm Situation Nat :=
  { source := federalSource "čl. 40 st. 7"
    enacted := 20140814
    scope := fun s => s.age < 14 ∧ s.failure = .supervision ∧ s.couldSupervise = true ∧ s.atFault = true
    overrides := clause
    deontic := .duty fun s fine => Within s.offence.least s.offence.most s.mitigated fine }

/-- A boy of 13, left alone in the afternoon by a parent who could have watched him, shouts and quarrels in a park; no mitigating circumstances. -/
def park : Situation :=
  { carer := .parent, age := 13, ward := false, offence := .cl9, failure := .supervision, couldSupervise := true, atFault := true,
    mitigated := false }

/-- The witness in words: ŽZH čl. 13 tač. c fines the parent of the boy in the park 200 to 800 KM; ZP čl. 40 st. 7 has the parent punished as if they
had quarrelled themselves, which costs 50 KM. No fine is both. -/
theorem conflict : GenuineConflict parentFine asIfOwn :=
  ⟨park,
    ⟨Norm.applies_of_no_exceptions rfl ⟨Or.inl rfl, Or.inl (by decide), by decide, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨by decide, rfl, rfl, rfl⟩, by
      intro f h
      simp [Within, park, Offence.least, Offence.most] at h
      omega⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩

/-! ## Where a fine honours both -/

/-- With mitigating circumstances one fine honours both: 50 KM. -/
theorem shared_if_mitigated : Within 200 800 true 50 ∧ Within 50 50 true 50 := by
  constructor <;> simp [Within]

/-- For a child's offence under čl. 10 the bands meet, for example at 400 KM. -/
theorem shared_for_graver_offence :
    Within 200 800 false 400 ∧ Within (Offence.least .cl10) (Offence.most .cl10) false 400 := by
  constructor <;> simp [Within, Offence.least, Offence.most]

/-! ## The readings not taken -/

/-- The fines if the neglect and the child's offence attributed to the parent are two misdemeanours (ZP čl. 24: one fine fixed for each). -/
structure TwoFines where
  neglect : Nat
  attributed : Nat

def neglectAlone : Norm Situation TwoFines :=
  { source := parentFine.source, enacted := parentFine.enacted, scope := parentFine.scope, exceptions := parentFine.exceptions
    deontic := .duty fun s f => Within 200 800 s.mitigated f.neglect }

def attributedAlone : Norm Situation TwoFines :=
  { source := asIfOwn.source, enacted := asIfOwn.enacted, scope := asIfOwn.scope, overrides := clause
    deontic := .duty fun s f => Within s.offence.least s.offence.most s.mitigated f.attributed }

/-- If they are two misdemeanours, each band bounds its own fine and nothing collides. -/
theorem no_collision_if_two : ¬ GenuineConflict neglectAlone attributedAlone := by
  intro ⟨s, ⟨_, _, h⟩, _⟩
  refine h ⟨200, s.offence.least⟩ ⟨Or.inl ⟨(by decide : 200 ≤ 200), (by decide : 200 ≤ 800)⟩, Or.inl ⟨Nat.le_refl _, ?_⟩⟩
  cases s.offence <;> decide

/-- The item kept to minors from 14 to 18 (ZP čl. 40 st. 8). -/
def olderMinorsOnly : Norm Situation Nat :=
  { parentFine with scope := fun s => parentFine.scope s ∧ 14 ≤ s.age }

theorem no_collision_if_older_minors_only : ¬ GenuineConflict olderMinorsOnly asIfOwn :=
  fun ⟨_, ⟨ha, hb, _⟩, _⟩ => Nat.not_lt.mpr ha.1.2 hb.1.1

end BihLaw.Findings.Bih2892
