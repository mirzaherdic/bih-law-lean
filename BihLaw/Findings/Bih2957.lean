import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2957: the parent of a child under 14 who joins a fight in public: at most 500 KM (SBK čl. 8 tač. o, čl. 9 tač. a) vs up to 1.500 KM, as for the child's own offence (FBiH Zakon o prekršajima čl. 40 st. 7)

Formalized in MH-2055.

**The cantonal law** ("SBK"): Zakon o prekršajima protiv javnog reda i mira Kantona Središnja Bosna, Službene novine Srednjobosanskog kantona 3/10, in
force on the eighth day after publication (čl. 20); the issue's day is not known, so `enacted` is left out. No date matters between two legal orders.
* čl. 8: 'Prekršaj protiv javnog reda i mira čini: … b) tko na javnom mjestu narušava javni red i mir sudjelovanjem u tuči, …'
* čl. 8 tač. o: 'roditelji, usvojitelj, odnosno skrbnik maloljetnika koji je počinio prekršaj protiv javnog reda i mira propisan ovim zakonom, ako je
  činjenje prekršaja posljedica njihova propuštanja dužne skrbi o maloljetniku, a u mogućnosti su da takav nadzor obavljaju'
* čl. 8 tač. p: the same for a 'maloljetnik mlađi od 16 godina' whose offence was committed 'u vremenu od 23,00 do 06,00 sati'.
* čl. 9: a) 100 to 500 KM for tač. a), i), j), m), o), v), z); b) 200 to 1.000 KM for c), ć), č), d), dž), e), g), h), n), p), š), u), ž); c) 300 to
  1.500 KM for b), đ), f), k), l), lj), nj), r), s), t).

**The federal law** ("ZP"): Zakon o prekršajima, Službene novine Federacije BiH 63/14, 19/25, in force 14. 8. 2014 (19/25 left čl. 40 and 113 alone).
* čl. 40 st. 7: 'Kada je maloljetnik koji nije navršio 14 godina počinio prekršaj zbog propuštanja dužnog nadzora roditelja, usvojitelja, odnosno
  staratelja, a ove osobe su bile u mogućnosti da takav nadzor vrše, roditelj, usvojitelj ili staratelj maloljetnika bit će kažnjen za prekršaj kao da
  ga je sam učinio.'
* čl. 40 st. 8 lets a law fine the parent of a minor from 14 to 18.
* čl. 22 st. 3: within a range the court fixes the fine.
* čl. 19: in mitigating circumstances the fine may go below the least one laid down, not below the least of its kind (30 KM, čl. 22 st. 4).
* čl. 113 st. 2: 'U slučaju da su drugi zakoni u Federaciji u suprotnosti sa ovim zakonom primjenjivat će se ovaj zakon.'

**One misdemeanour or two (ZP čl. 24).** Read here as one, as in MH-2033 for two other cantons. Both provisions punish the same person for the same
omission with the same consequence, the child's offence; neither describes a fact or a harm the other leaves out in the witness. ZP čl. 40 st. 7 lays
down no fine of its own: it sends to the canton's fine for the child's offence, so čl. 12 st. 3 (each body fines breaches of its own rules) does not
give two fines either. This is an inference: the canton lists the neglect as a misdemeanour of its own, and `no_collision_if_two` proves that nothing
collides if the neglect and the child's offence attributed to the parent are two.

**'Maloljetnik'.** Read as everyone under 18, the child under 14 included, as in ZP čl. 40 itself ('maloljetnik koji nije navršio 14 godina'); tač. p
('maloljetnika mlađeg od 16 godina') has no lower age either. `no_collision_if_older_minors_only` proves the other reading: with the item kept to
minors from 14 to 18, whom ZP čl. 40 st. 8 leaves to such laws, nothing collides.

**The collision.** 1.000 KM lies within the range of the fight and above the parent's. Mitigation does not matter: it lowers a floor and lifts no
ceiling. The ranges meet from 300 to 500 KM (`shared_fine`), so what collides is the court's power to go higher. The floors differ too: SBK
allows 100 KM where the range of the fight begins at 300 KM (`conflict_floor`).

**Priority.** Two legal orders: neither the later nor the special law prevails and no cantonal clause yields. ZP čl. 113 st. 2 (`overrides`) has effect
in the framework only within one order; a cantonal law contrary to the ZP stays a finding (`docs/method/conflicts--fines-and-penalties.md`).

**Left out.** A reprimand (ZP čl. 27) in place of a fine needs circumstances that greatly lessen responsibility; the witness has none. A conditional
sentence (čl. 25) still fixes the fine.
-/

namespace BihLaw.Findings.Bih2957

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
  /-- A failure of due care that is not one of supervision. -/
  | otherCare
  deriving Repr, DecidableEq

/-- The provision that fines the child's offence. -/
inductive Offence where
  /-- Čl. 9 tač. a: a quarrel and shouting (čl. 8 tač. a), and others. -/
  | bandA
  /-- Čl. 9 tač. b: especially insolent conduct (čl. 8 tač. c), and others. -/
  | bandB
  /-- Čl. 9 tač. c: a fight (čl. 8 tač. b), and others. -/
  | bandC

/-- The least fine laid down for the offence, in KM. -/
def Offence.least : Offence → Nat
  | .bandA => 100
  | .bandB => 200
  | .bandC => 300

/-- The greatest fine laid down for the offence, in KM. -/
def Offence.most : Offence → Nat
  | .bandA => 500
  | .bandB => 1000
  | .bandC => 1500

theorem Offence.least_le_most (o : Offence) : o.least ≤ o.most := by
  cases o <;> first | decide | assumption

/-- A misdemeanour court (or authorised body) dealing with the carer of a person who committed an offence of the SBK. -/
structure Situation where
  carer : Carer
  /-- The age of the child when the offence was committed. -/
  age : Nat
  /-- The child's offence, by the provision that fines it. -/
  offence : Offence
  /-- The failure the offence is a consequence of. -/
  failure : Failure
  /-- 'u mogućnosti da takav nadzor vrše'. -/
  couldSupervise : Bool
  /-- The carer is at fault, negligence being enough (ZP čl. 2 st. 2, 5). -/
  atFault : Bool
  /-- Committed between 23 and 6 o'clock. -/
  night : Bool
  /-- The conditions of ZP čl. 19 for a milder fine are met. -/
  mitigated : Bool

/-- A fine in KM within a band; with mitigation (ZP čl. 19) also below it, from 30 KM. -/
def Within (lo hi : Nat) (mitigated : Bool) (fine : Nat) : Prop :=
  (lo ≤ fine ∧ fine ≤ hi) ∨ (mitigated = true ∧ 30 ≤ fine ∧ fine ≤ hi)

def cantonalSource (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law, act := "Zakon o prekršajima protiv javnog reda i mira Kantona Središnja Bosna",
    gazette := "Službene novine Srednjobosanskog kantona 3/10", article := article }

def federalSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o prekršajima",
    gazette := "Službene novine Federacije BiH 63/14, 19/25", article := article }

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

/-- The same norm of the ZP as the power it gives the court: any amount within the range of the child's offence (čl. 22 st. 3). -/
def mayAsIfOwn : Norm Situation Nat :=
  { asIfOwn with deontic := .permission fun s fine => Within s.offence.least s.offence.most s.mitigated fine }

/-- SBK čl. 8 tač. p with čl. 9 tač. b (above). Conditions: a minor under 16, an offence between 23 and 6 o'clock that follows from a failure of due care
by a carer who could supervise and is at fault. Compliant: a fine of 200 to 1.000 KM. -/
def parentFineNight : Norm Situation Nat :=
  { source := cantonalSource "čl. 8 tač. p"
    scope := fun s => s.age < 16 ∧ s.night = true ∧ s.failure ≠ .none ∧ s.couldSupervise = true ∧ s.atFault = true
    deontic := .duty fun s fine => Within 200 1000 s.mitigated fine }

/-- SBK čl. 8 tač. o with čl. 9 tač. a (quoted above). Conditions: a minor's offence that follows from a failure of due care by a carer who could supervise
and is at fault. Tač. p takes the minor under 16 at night out of it (the narrower item). Compliant: a fine of 100 to 500 KM. -/
def parentFine : Norm Situation Nat :=
  { source := cantonalSource "čl. 8 tač. o"
    scope := fun s => s.age < 18 ∧ s.failure ≠ .none ∧ s.couldSupervise = true ∧ s.atFault = true
    exceptions := [{ source := cantonalSource "čl. 8 tač. p", holds := parentFineNight.scope }]
    deontic := .duty fun s fine => Within 100 500 s.mitigated fine }

/-- A girl of 13, left alone in the afternoon by a parent who could have watched her, joins a fight in the street; no mitigating circumstances. -/
def street : Situation :=
  { carer := .parent, age := 13, offence := .bandC, failure := .supervision, couldSupervise := true, atFault := true, night := false,
    mitigated := false }

theorem parentFine_applies : parentFine.applies street :=
  ⟨⟨by decide, by decide, rfl, rfl⟩, by
    intro e he h
    simp [parentFine] at he
    subst he
    exact absurd h.2.1 (by decide)⟩

/-- The witness in words: the court fines the parent of the girl in the fight 1.000 KM. ZP čl. 40 st. 7 allows it, since the fight costs 300 to 1.500 KM;
SBK čl. 9 tač. a stops at 500 KM. -/
theorem conflict : GenuineConflict mayAsIfOwn parentFine :=
  ⟨street,
    ⟨Norm.applies_of_no_exceptions rfl ⟨by decide, rfl, rfl, rfl⟩, parentFine_applies, 1000, Or.inl (by decide), by
      intro h
      simp [Within, street] at h⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩

/-- SBK čl. 8 tač. o as the power to go down to 100 KM. -/
def mayParentFine : Norm Situation Nat :=
  { parentFine with deontic := .permission fun s fine => Within 100 500 s.mitigated fine }

/-- The floors: 100 KM is allowed by the SBK and below the least fine for the fight. -/
theorem conflict_floor : GenuineConflict mayParentFine asIfOwn :=
  ⟨street,
    ⟨parentFine_applies, Norm.applies_of_no_exceptions rfl ⟨by decide, rfl, rfl, rfl⟩, 100, Or.inl (by decide), by
      intro h
      simp [Within, street, Offence.least, Offence.most] at h⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩

/-- The same fight at 23.30: 1.200 KM is within the range of the fight and above that of tač. p. -/
theorem conflict_night : GenuineConflict mayAsIfOwn parentFineNight :=
  ⟨{ street with night := true },
    ⟨Norm.applies_of_no_exceptions rfl ⟨by decide, rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨by decide, rfl, by decide, rfl, rfl⟩,
      1200, Or.inl (by decide), by
      intro h
      simp [Within, street] at h⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩

/-! ## Where a fine honours both -/

/-- A fine of 400 KM is within both ranges. -/
theorem shared_fine : Within 100 500 false 400 ∧ Within (Offence.least .bandC) (Offence.most .bandC) false 400 := by
  constructor <;> simp [Within, Offence.least, Offence.most]

/-- For a quarrel (čl. 8 tač. a) the two ranges are the same. -/
theorem same_for_quarrel : Offence.least .bandA = 100 ∧ Offence.most .bandA = 500 := ⟨rfl, rfl⟩

/-! ## The readings not taken -/

/-- The fines if the neglect and the child's offence attributed to the parent are two misdemeanours (ZP čl. 24: one fine fixed for each). -/
structure TwoFines where
  neglect : Nat
  attributed : Nat

def neglectAlone : Norm Situation TwoFines :=
  { source := parentFine.source, enacted := parentFine.enacted, scope := parentFine.scope, exceptions := parentFine.exceptions
    deontic := .duty fun s f => Within 100 500 s.mitigated f.neglect }

def attributedAlone : Norm Situation TwoFines :=
  { source := asIfOwn.source, enacted := asIfOwn.enacted, scope := asIfOwn.scope, overrides := clause
    deontic := .duty fun s f => Within s.offence.least s.offence.most s.mitigated f.attributed }

/-- If they are two misdemeanours, each band bounds its own fine and nothing collides. -/
theorem no_collision_if_two : ¬ GenuineConflict neglectAlone attributedAlone := by
  intro ⟨s, ⟨_, _, h⟩, _⟩
  exact h ⟨100, s.offence.least⟩
    ⟨Or.inl ⟨(by decide : 100 ≤ 100), (by decide : 100 ≤ 500)⟩, Or.inl ⟨Nat.le_refl _, s.offence.least_le_most⟩⟩

/-- The item kept to minors from 14 to 18 (ZP čl. 40 st. 8). -/
def olderMinorsOnly : Norm Situation Nat :=
  { parentFine with scope := fun s => parentFine.scope s ∧ 14 ≤ s.age }

theorem no_collision_if_older_minors_only : ¬ GenuineConflict olderMinorsOnly asIfOwn :=
  fun ⟨_, ⟨ha, hb, _⟩, _⟩ => Nat.not_lt.mpr ha.1.2 hb.1.1

end BihLaw.Findings.Bih2957
