import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2958: the parent of a child under 14 who quarrels in public: 500 to 1.000 KM (HNK čl. 5 st. 4 tač. k) vs the fine for the child's own offence, 100 KM (FBiH Zakon o prekršajima čl. 40 st. 7)

Formalized in MH-2055.

**The cantonal law** ("HNK"): Zakon o javnom redu i miru, Službene novine Hercegovačko-neretvanskog kantona 9/09 of 31. 12. 2009, in force on the eighth
day after publication (čl. 19): 8. 1. 2010.
* čl. 5 st. 1: 'Novčanom kaznom od 100,00 KM će se kazniti za prekršaj: a) ko na javnom mjestu narušava javni red i mir svađom, vikom, nepristojnim ili
  drskim ponašanjem'. A fixed fine (ZP čl. 22 st. 1), 'od' introducing the amount: the other paragraphs give two amounts.
* čl. 5 st. 4: 'Novčanom kaznom od 500,00 - 1.000,00 KM će se kazniti za prekršaj : … k) roditelj ili staratelj maloljetnika ili štićenika koji je učinio
  prekršaj protiv javnog reda i mira propisan ovim Zakonom, ako je izvršenje prekršaja posljedica njihovog propuštanja dužnog staranja o maloljetniku
  ili štićeniku, a u mogućnosti su da takav nadzor obavljaju.'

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

**'Maloljetnik'.** Read as everyone under 18, the child under 14 included, as in ZP čl. 40 itself ('maloljetnik koji nije navršio 14 godina'). The HNK
uses it so too: čl. 5 st. 2 tač. k fines the parent of a 'maloljetnik' found alone at night and excepts some older than 15.
`no_collision_if_older_minors_only` proves the other reading: with the item kept to minors from 14 to 18, whom ZP čl. 40 st. 8 leaves to such laws,
nothing collides.

**Persons.** The HNK names the parent and the guardian, not the adopter; the witness is a parent.

**Priority.** Two legal orders: neither the later nor the special law prevails and no cantonal clause yields. ZP čl. 113 st. 2 (`overrides`) has effect
in the framework only within one order; a cantonal law contrary to the ZP stays a finding (`docs/method/conflicts--fines-and-penalties.md`).

**Left out.** A reprimand (ZP čl. 27) in place of a fine needs circumstances that greatly lessen responsibility; the witness has none. A conditional
sentence (čl. 25) still fixes the fine.
-/

namespace BihLaw.Findings.Bih2958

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
  /-- Čl. 5 st. 1: a quarrel, shouting, indecent or insolent conduct, and others. -/
  | st1
  /-- Čl. 5 st. 2. -/
  | st2
  /-- Čl. 5 st. 3. -/
  | st3
  /-- Čl. 5 st. 4: a fight, and others. -/
  | st4

/-- The least fine laid down for the offence, in KM. -/
def Offence.least : Offence → Nat
  | .st1 => 100
  | .st2 => 200
  | .st3 => 400
  | .st4 => 500

/-- The greatest fine laid down for the offence, in KM. -/
def Offence.most : Offence → Nat
  | .st1 => 100
  | .st2 => 500
  | .st3 => 700
  | .st4 => 1000

theorem Offence.least_le_most (o : Offence) : o.least ≤ o.most := by
  cases o <;> first | decide | assumption

/-- A misdemeanour court (or authorised body) dealing with the carer of a person who committed an offence of the HNK. -/
structure Situation where
  carer : Carer
  /-- The age of the child when the offence was committed. -/
  age : Nat
  /-- 'štićenik', a person under guardianship, of any age. -/
  ward : Bool
  /-- The child's offence, by the provision that fines it. -/
  offence : Offence
  /-- The failure the offence is a consequence of. -/
  failure : Failure
  /-- 'u mogućnosti da takav nadzor vrše'. -/
  couldSupervise : Bool
  /-- The carer is at fault, negligence being enough (ZP čl. 2 st. 2, 5). -/
  atFault : Bool
  /-- The conditions of ZP čl. 19 for a milder fine are met. -/
  mitigated : Bool

/-- A fine in KM within a band; with mitigation (ZP čl. 19) also below it, from 30 KM. -/
def Within (lo hi : Nat) (mitigated : Bool) (fine : Nat) : Prop :=
  (lo ≤ fine ∧ fine ≤ hi) ∨ (mitigated = true ∧ 30 ≤ fine ∧ fine ≤ hi)

def cantonalSource (article : String) : Source :=
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .law, act := "Zakon o javnom redu i miru",
    gazette := "Službene novine Hercegovačko-neretvanskog kantona 9/09", article := article }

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

/-- HNK čl. 5 st. 4 tač. k (quoted above). Conditions: a parent or guardian; the offence of a minor or ward that follows from a failure of due care; the
carer could supervise and is at fault. Compliant: a fine of 500 to 1.000 KM. -/
def parentFine : Norm Situation Nat :=
  { source := cantonalSource "čl. 5 st. 4 tač. k"
    enacted := 20100108
    scope := fun s => s.carer ≠ .adopter ∧ (s.age < 18 ∨ s.ward = true) ∧ s.failure ≠ .none ∧ s.couldSupervise = true ∧ s.atFault = true
    deontic := .duty fun s fine => Within 500 1000 s.mitigated fine }

/-- A boy of 13, left alone by a parent who could have watched him, shouts and quarrels in a park; no mitigating circumstances. -/
def park : Situation :=
  { carer := .parent, age := 13, ward := false, offence := .st1, failure := .supervision, couldSupervise := true, atFault := true, mitigated := false }

/-- The witness in words: HNK čl. 5 st. 4 tač. k fines the parent of the boy in the park 500 to 1.000 KM; ZP čl. 40 st. 7 has the parent punished as if
they had quarrelled themselves, which costs 100 KM. No fine is both. -/
theorem conflict : GenuineConflict parentFine asIfOwn :=
  ⟨park,
    ⟨Norm.applies_of_no_exceptions rfl ⟨by decide, Or.inl (by decide), by decide, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨by decide, rfl, rfl, rfl⟩, by
      intro f h
      simp [Within, park, Offence.least, Offence.most] at h
      omega⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩

/-! ## Where a fine honours both -/

/-- With mitigating circumstances one fine honours both: 100 KM. -/
theorem shared_if_mitigated : Within 500 1000 true 100 ∧ Within 100 100 true 100 := by
  constructor <;> simp [Within]

/-- For a fight (čl. 5 st. 4 tač. a) the two ranges are the same. -/
theorem same_for_fight : Offence.least .st4 = 500 ∧ Offence.most .st4 = 1000 := ⟨rfl, rfl⟩

/-! ## The readings not taken -/

/-- The fines if the neglect and the child's offence attributed to the parent are two misdemeanours (ZP čl. 24: one fine fixed for each). -/
structure TwoFines where
  neglect : Nat
  attributed : Nat

def neglectAlone : Norm Situation TwoFines :=
  { source := parentFine.source, enacted := parentFine.enacted, scope := parentFine.scope, exceptions := parentFine.exceptions
    deontic := .duty fun s f => Within 500 1000 s.mitigated f.neglect }

def attributedAlone : Norm Situation TwoFines :=
  { source := asIfOwn.source, enacted := asIfOwn.enacted, scope := asIfOwn.scope, overrides := clause
    deontic := .duty fun s f => Within s.offence.least s.offence.most s.mitigated f.attributed }

/-- If they are two misdemeanours, each band bounds its own fine and nothing collides. -/
theorem no_collision_if_two : ¬ GenuineConflict neglectAlone attributedAlone := by
  intro ⟨s, ⟨_, _, h⟩, _⟩
  exact h ⟨500, s.offence.least⟩
    ⟨Or.inl ⟨(by decide : 500 ≤ 500), (by decide : 500 ≤ 1000)⟩, Or.inl ⟨Nat.le_refl _, s.offence.least_le_most⟩⟩

/-- The item kept to minors from 14 to 18 (ZP čl. 40 st. 8). -/
def olderMinorsOnly : Norm Situation Nat :=
  { parentFine with scope := fun s => parentFine.scope s ∧ 14 ≤ s.age }

theorem no_collision_if_older_minors_only : ¬ GenuineConflict olderMinorsOnly asIfOwn :=
  fun ⟨_, ⟨ha, hb, _⟩, _⟩ => Nat.not_lt.mpr ha.1.2 hb.1.1

end BihLaw.Findings.Bih2958
