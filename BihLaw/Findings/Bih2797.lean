import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2797: the parent of a child under 14 who quarrels in public: 100 to 300 KM (ZDK čl. 3 st. 1 tač. 25, čl. 6 st. 1 tač. 3) vs the fine for the child's own offence, 50 KM (FBiH Zakon o prekršajima čl. 40 st. 7)

Formalized in MH-2682.

**The cantonal law** ("ZDK"): Zakon o javnom redu i miru, Službene novine Zeničko-dobojskog kantona 12/16 – prečišćeni tekst, 6/17, 10/21 (the two
amending laws applied in `corpus/`; neither changed the items used here).
* čl. 3 st. 1: 'Prekršaj javnog reda i mira čini: 1. ko na javnom mjestu narušava javni red i mir svađom, vikom, nepristojnim ili drskim ponašanjem; …
  25. roditelj, usvojilac, odnosno staralac maloljetnika koji je učinio prekršaj protiv javnog reda i mira propisan ovim zakonom, ako je izvršenje
  prekršaja posljedica njihovog propuštanja dužnog staranja o maloljetniku, a u mogućnosti su da takav nadzor vrše;'
* čl. 6 st. 1: 'Učinilac će se kazniti: … 3. za prekršaj iz člana 3. tačka 8., 10., 11., 12., 19., 23., 24., 25 i 26. ovog zakona novčanom kaznom od
  100- 300 KM. 4. za prekršaj iz člana 3. tačka 1. ovog zakona novčanom kaznom od 50 KM.' The second is a fixed fine (ZP čl. 22 st. 1).
* čl. 3 st. 1 tač. 26 (a child found in public at night without supervision) is another breach; the witness is in the afternoon.

**The federal law** ("ZP"): Zakon o prekršajima, Službene novine Federacije BiH 63/14, 19/25, in force 14. 8. 2014 (19/25 left čl. 40 and 113 alone).
* čl. 40 st. 7: 'Kada je maloljetnik koji nije navršio 14 godina počinio prekršaj zbog propuštanja dužnog nadzora roditelja, usvojitelja, odnosno
  staratelja, a ove osobe su bile u mogućnosti da takav nadzor vrše, roditelj, usvojitelj ili staratelj maloljetnika bit će kažnjen za prekršaj kao da
  ga je sam učinio.'
* čl. 40 st. 8 lets a law fine the parent of a minor from 14 to 18.
* čl. 19: in mitigating circumstances the fine may go below the least one laid down, not below the least of its kind (30 KM, čl. 22 st. 4).
* čl. 113 st. 2: 'U slučaju da su drugi zakoni u Federaciji u suprotnosti sa ovim zakonom primjenjivat će se ovaj zakon.'

**One misdemeanour or two (ZP čl. 24).** Read here as one. Both provisions punish the same person for the same omission with the same consequence,
the child's offence, and under the same condition ('u mogućnosti'); neither describes a fact or a harm the other leaves out in the witness. ZP čl. 40
st. 7 lays down no fine of its own: it sends to the canton's fine for the child's offence, so čl. 12 st. 3 (each body fines breaches of its own rules)
does not give two fines either. This is an inference: `no_collision_if_two` proves that nothing collides if the neglect and the child's offence
attributed to the parent are two misdemeanours.

**'Maloljetnik'.** Read as everyone under 18, the child under 14 included, as in ZP čl. 40 itself ('maloljetnik koji nije navršio 14 godina'). The ZDK
does not define it; tač. 26 says 'malodobno dijete' for a minor of any age. `no_collision_if_older_minors_only` proves the other reading: with the item
kept to minors from 14 to 18, whom ZP čl. 40 st. 8 leaves to such laws, nothing collides.

**Priority.** Two legal orders: neither the later nor the special law prevails and no cantonal clause yields. In one order the ZP's rule would be the
narrower (under 14; supervision only) and would prevail. ZP čl. 113 st. 2 (`overrides`) has effect in the framework only within one order; a cantonal
law contrary to the ZP stays a finding (`docs/method/conflicts--fines-and-penalties.md`).

**Left out.** A reprimand (ZP čl. 27) in place of a fine needs circumstances that greatly lessen responsibility; the witness has none. A conditional
sentence (čl. 25) still fixes the fine.
-/

namespace BihLaw.Findings.Bih2797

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
  /-- A failure of due care ('dužno staranje') that is not one of supervision. -/
  | otherCare
  deriving Repr, DecidableEq

/-- The provision that fines the minor's offence. -/
inductive Offence where
  /-- Čl. 6 st. 1 tač. 1: items 2 (a fight), 3, 4, 5, 13, 17, 18, 22, 27, 28. -/
  | p1
  /-- Čl. 6 st. 1 tač. 2: items 6, 7, 9, 14, 15, 16, 20, 21. -/
  | p2
  /-- Čl. 6 st. 1 tač. 3: items 8, 10, 11, 12, 19, 23, 24 (25 and 26 are offences of the carer). -/
  | p3
  /-- Čl. 6 st. 1 tač. 4: item 1, a quarrel, shouting, indecent or insolent conduct. -/
  | p4
  /-- Čl. 6 st. 1 tač. 5: item 29. -/
  | p5
  deriving Repr, DecidableEq

/-- The least fine laid down for the offence, in KM. -/
def Offence.least : Offence → Nat
  | .p1 => 200
  | .p2 => 150
  | .p3 => 100
  | .p4 => 50
  | .p5 => 100

/-- The greatest fine laid down for the offence, in KM. -/
def Offence.most : Offence → Nat
  | .p1 => 500
  | .p2 => 400
  | .p3 => 300
  | .p4 => 50
  | .p5 => 500

/-- A misdemeanour court (or authorised body) dealing with the carer of a minor who committed an offence of the ZDK. -/
structure Situation where
  carer : Carer
  /-- The minor's age when the offence was committed. -/
  age : Nat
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
  { jurisdiction := .canton "Zeničko-dobojski", rank := .law, act := "Zakon o javnom redu i miru",
    gazette := "Službene novine Zeničko-dobojskog kantona 12/16 – prečišćeni tekst, 6/17, 10/21", article := article }

def federalSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o prekršajima",
    gazette := "Službene novine Federacije BiH 63/14, 19/25", article := article }

/-- ZP čl. 113 st. 2: the ZP applies where other laws in the Federation are contrary to it. -/
def clause (src : Source) : Prop :=
  src.rank = .law ∧ (src.jurisdiction = .fbih ∨ ∃ n, src.jurisdiction = .canton n) ∧ src.act ≠ "Zakon o prekršajima"

/-- The conditions of the canton's item: a parent, adopter or guardian of a minor whose offence follows from a failure of due care, who could supervise
and is at fault. -/
def neglectScope (s : Situation) : Prop :=
  s.age < 18 ∧ s.failure ≠ .none ∧ s.couldSupervise = true ∧ s.atFault = true

/-- The conditions of ZP čl. 40 st. 7 (quoted above): the minor was under 14, the offence follows from a failure of due supervision, the carer could
supervise and is at fault. -/
def asIfOwnScope (s : Situation) : Prop :=
  s.age < 14 ∧ s.failure = .supervision ∧ s.couldSupervise = true ∧ s.atFault = true

/-- ZDK čl. 3 st. 1 tač. 25 with čl. 6 st. 1 tač. 3 (quoted above). Compliant: a fine of 100 to 300 KM. The date is that of the consolidated text's
issue (5. 12. 2016); when the item was first enacted was not established, and across two legal orders no rule uses it. -/
def parentFine : Norm Situation Nat :=
  { source := cantonalSource "čl. 3 st. 1 tač. 25, čl. 6 st. 1 tač. 3"
    enacted := 20161205
    scope := neglectScope
    deontic := .duty fun s fine => Within 100 300 s.mitigated fine }

/-- ZP čl. 40 st. 7. Compliant: the fine laid down for the offence the child committed ('kao da ga je sam učinio'). -/
def asIfOwn : Norm Situation Nat :=
  { source := federalSource "čl. 40 st. 7"
    enacted := 20140814
    scope := asIfOwnScope
    overrides := clause
    deontic := .duty fun s fine => Within s.offence.least s.offence.most s.mitigated fine }

/-- A boy of 13, left alone in the afternoon by a parent who could have watched him, shouts and quarrels in a park; no mitigating circumstances. -/
def park : Situation :=
  { carer := .parent, age := 13, offence := .p4, failure := .supervision, couldSupervise := true, atFault := true, mitigated := false }

/-- The witness in words: ZDK čl. 3 item 25 and čl. 6 fine the parent of the boy in the park 100 to 300 KM; ZP čl. 40 st. 7 has the parent punished as
if they had quarrelled themselves, which costs 50 KM. No fine is both. -/
theorem conflict : GenuineConflict parentFine asIfOwn :=
  ⟨park,
    ⟨Norm.applies_of_no_exceptions rfl ⟨by decide, by decide, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨by decide, rfl, rfl, rfl⟩, by
      intro f h
      simp [Within, park, Offence.least, Offence.most] at h
      omega⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩

/-! ## Where a fine honours both -/

/-- With mitigating circumstances one fine honours both: 50 KM. -/
theorem shared_if_mitigated : Within 100 300 true 50 ∧ Within 50 50 true 50 := by
  constructor <;> simp [Within]

/-- For every other offence of the child 200 KM honours both: the collision is that of item 1 alone. -/
theorem shared_for_other_offences (o : Offence) (h : o ≠ .p4) (m : Bool) :
    Within 100 300 m 200 ∧ Within o.least o.most m 200 := by
  cases o <;> simp_all [Within, Offence.least, Offence.most]

/-! ## The readings not taken -/

/-- The fines if the neglect and the child's offence attributed to the parent are two misdemeanours (ZP čl. 24: one fine fixed for each). -/
structure TwoFines where
  neglect : Nat
  attributed : Nat

def neglectAlone : Norm Situation TwoFines :=
  { source := parentFine.source, enacted := parentFine.enacted, scope := neglectScope
    deontic := .duty fun s f => Within 100 300 s.mitigated f.neglect }

def attributedAlone : Norm Situation TwoFines :=
  { source := asIfOwn.source, enacted := asIfOwn.enacted, scope := asIfOwnScope, overrides := clause
    deontic := .duty fun s f => Within s.offence.least s.offence.most s.mitigated f.attributed }

/-- If they are two misdemeanours, each band bounds its own fine and nothing collides. -/
theorem no_collision_if_two : ¬ GenuineConflict neglectAlone attributedAlone := by
  intro ⟨s, ⟨_, _, h⟩, _⟩
  refine h ⟨100, s.offence.least⟩ ⟨Or.inl ⟨(by decide : 100 ≤ 100), (by decide : 100 ≤ 300)⟩, Or.inl ⟨Nat.le_refl _, ?_⟩⟩
  cases s.offence <;> decide

/-- The item kept to minors from 14 to 18 (ZP čl. 40 st. 8). -/
def olderMinorsOnly : Norm Situation Nat :=
  { parentFine with scope := fun s => neglectScope s ∧ 14 ≤ s.age }

theorem no_collision_if_older_minors_only : ¬ GenuineConflict olderMinorsOnly asIfOwn :=
  fun ⟨_, ⟨ha, hb, _⟩, _⟩ => Nat.not_lt.mpr ha.1.2 hb.1.1

end BihLaw.Findings.Bih2797
