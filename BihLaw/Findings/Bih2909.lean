import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2909: the parent of a child under 14 who quarrels in public at night: 300 to 1.500 KM (BPK čl. 7 st. 5 tač. k) vs the fine for the child's own offence, 100 KM (FBiH Zakon o prekršajima čl. 40 st. 7)

Formalized in MH-2683, on the shape of BIH-2891.

**The cantonal law** ("BPK"): Закон о прекршајима против јавног реда и мира у Босанско-подрињском кантону Горажде,
Službene novine Bosansko-podrinjskog kantona Goražde 11/14 of 1. 8. 2014, in force on the eighth day after publication (čl. 15): 9. 8. 2014. No amendment found.
* čl. 7 st. 1: 'Новчаном казном од 100,00 КМ ће се казнити за прекршај: а) ко на јавном мјесту нарушава јавни ред и мир свађом, виком, непристојним или
  дрским понашањем'. A fixed fine (ZP čl. 22 st. 1), 'од' introducing the amount.
* čl. 7 st. 4: 'Новчаном казном од 250,00 до 1.000,00 КМ ће се казнити за прекршај: … г) родитељ, усвојилац, односно старалац малољетника који у вријеме
  извршења прекршаја није навршио 16 година живота (млађи малољетник), који је учинио прекршај против јавног реда и мира прописан овим Законом, ако је
  извршење прекршаја посљедица његовог пропуштања дужног старања о малољетнику, а у могућности је да такав надзор врши.'
* čl. 7 st. 5: 'Новчаном казном од 300,00 до 1.500,00 КМ ће се казнити за прекршај: … к) родитељ, усвојилац и старалац малољетника млађег од 16 година,
  који је у периоду од 23,00 до 06,00 сати учинио прекршај против јавног реда и мира прописан овим Законом, ако је извршење прекршаја посљедица његовог
  пропуштања дужног старања о малољетнику, а у могућности је да такав надзор врши.'

**The federal law** ("ZP"): Zakon o prekršajima, Službene novine Federacije BiH 63/14, 19/25, in force 14. 8. 2014 (19/25 left čl. 40 and 113 alone).
* čl. 40 st. 7: 'Kada je maloljetnik koji nije navršio 14 godina počinio prekršaj zbog propuštanja dužnog nadzora roditelja, usvojitelja, odnosno
  staratelja, a ove osobe su bile u mogućnosti da takav nadzor vrše, roditelj, usvojitelj ili staratelj maloljetnika bit će kažnjen za prekršaj kao da
  ga je sam učinio.'
* čl. 40 st. 8 lets a law fine the parent of a minor from 14 to 18.
* čl. 19: in mitigating circumstances the fine may go below the least one laid down, not below the least of its kind (30 KM, čl. 22 st. 4).
* čl. 113 st. 2: 'U slučaju da su drugi zakoni u Federaciji u suprotnosti sa ovim zakonom primjenjivat će se ovaj zakon.'

**One misdemeanour or two (ZP čl. 24).** Read here as one, as in BIH-2891 and BIH-2892. Both provisions punish the same person for the same omission
with the same consequence, the child's offence; neither describes a fact or a harm the other leaves out in the witness. ZP čl. 40 st. 7 lays down no
fine of its own: it sends to the canton's fine for the child's offence, so čl. 12 st. 3 (each body fines breaches of its own rules) does not give two
fines either. This is an inference: `no_collision_if_two` proves that nothing collides if the neglect and the child's offence attributed to the parent
are two misdemeanours.

**Whom the items reach.** Both speak of a minor under 16 and name no lower age, so by their words the child under 14 is included, as 'maloljetnik' includes
it in ZP čl. 40 ('maloljetnik koji nije navršio 14 godina'). The day item adds 'млађи малољетник' in brackets, which in ZP čl. 41 st. 1 means 14 to 16
years; so the theorem `conflict` rests on the night item, which has no such words, and `conflict_day` takes the day item by its first words. For the
other reading, both items kept to minors from 14 to 16, whom ZP čl. 40 st. 8 leaves to such laws, nothing collides (`no_collision_if_older_minors_only`,
`no_collision_by_day_if_older_minors_only`).

**Priority.** Two legal orders: neither the later nor the special law prevails and no cantonal clause yields. ZP čl. 113 st. 2 (`overrides`) has effect
in the framework only within one order; a cantonal law contrary to the ZP stays a finding (`docs/method/conflicts--fines-and-penalties.md`).

**Left out.** A reprimand (ZP čl. 27) in place of a fine needs circumstances that greatly lessen responsibility; the witness has none. A conditional
sentence (čl. 25) still fixes the fine.
-/

namespace BihLaw.Findings.Bih2909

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
  /-- Čl. 7 st. 1: a quarrel, shouting, indecent or insolent conduct. -/
  | st1
  /-- Čl. 7 st. 2. -/
  | st2
  /-- Čl. 7 st. 3. -/
  | st3
  /-- Čl. 7 st. 4. -/
  | st4
  /-- Čl. 7 st. 5. -/
  | st5
  deriving Repr, DecidableEq

/-- The least fine laid down for the offence, in KM. -/
def Offence.least : Offence → Nat
  | .st1 => 100
  | .st2 => 150
  | .st3 => 200
  | .st4 => 250
  | .st5 => 300

/-- The greatest fine laid down for the offence, in KM. -/
def Offence.most : Offence → Nat
  | .st1 => 100
  | .st2 => 600
  | .st3 => 700
  | .st4 => 1000
  | .st5 => 1500

/-- A misdemeanour court (or authorised body) dealing with the carer of a minor who committed an offence of the BPK law. -/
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
  /-- Committed between 23 and 6 o'clock. -/
  night : Bool
  /-- The conditions of ZP čl. 19 for a milder fine are met. -/
  mitigated : Bool
  deriving Repr

/-- A fine in KM within a band; with mitigation (ZP čl. 19) also below it, from 30 KM. -/
def Within (lo hi : Nat) (mitigated : Bool) (fine : Nat) : Prop :=
  (lo ≤ fine ∧ fine ≤ hi) ∨ (mitigated = true ∧ 30 ≤ fine ∧ fine ≤ hi)

def cantonalSource (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .law, act := "Закон о прекршајима против јавног реда и мира у Босанско-подрињском кантону Горажде",
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 11/14", article := article }

def federalSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o prekršajima",
    gazette := "Službene novine Federacije BiH 63/14, 19/25", article := article }

/-- BPK čl. 7 st. 5 tač. k (quoted above). Conditions: the minor was under 16, committed the offence between 23 and 6 o'clock, the offence follows from a
failure of due care, the carer could supervise and is at fault. Compliant: a fine of 300 to 1.500 KM. -/
def parentFineNight : Norm Situation Nat :=
  { source := cantonalSource "čl. 7 st. 5 tač. k"
    enacted := 20140809
    scope := fun s => s.age < 16 ∧ s.night = true ∧ s.failure ≠ .none ∧ s.couldSupervise = true ∧ s.atFault = true
    deontic := .duty fun s fine => Within 300 1500 s.mitigated fine }

/-- BPK čl. 7 st. 4 tač. g (quoted above). Conditions: an offence of a minor under 16 that follows from a failure of due care by a carer who could supervise and is at
fault. St. 5 tač. k takes the minor under 16 at night out of it (the narrower item). Compliant: a fine of 250 to 1.000 KM. -/
def parentFine : Norm Situation Nat :=
  { source := cantonalSource "čl. 7 st. 4 tač. g"
    enacted := 20140809
    scope := fun s => s.age < 16 ∧ s.failure ≠ .none ∧ s.couldSupervise = true ∧ s.atFault = true
    exceptions := [{ source := cantonalSource "čl. 7 st. 5 tač. k", holds := parentFineNight.scope }]
    deontic := .duty fun s fine => Within 250 1000 s.mitigated fine }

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

/-- A boy of 13, left without supervision by a parent who could have watched him, shouts and quarrels in a park at 23.30; no mitigating circumstances. -/
def parkAtNight : Situation :=
  { carer := .parent, age := 13, offence := .st1, failure := .supervision, couldSupervise := true, atFault := true, night := true,
    mitigated := false }

/-- The witness in words: BPK čl. 7 st. 5 tač. k fines the parent of the boy in the park 300 to 1.500 KM; ZP čl. 40 st. 7 has the parent punished as if
they had quarrelled themselves, which costs 100 KM. No fine is both. -/
theorem conflict : GenuineConflict parentFineNight asIfOwn :=
  ⟨parkAtNight,
    ⟨Norm.applies_of_no_exceptions rfl ⟨by decide, rfl, by decide, rfl, rfl⟩,
      Norm.applies_of_no_exceptions rfl ⟨by decide, rfl, rfl, rfl⟩, by
      intro f h
      simp [Within, parkAtNight, Offence.least, Offence.most] at h
      omega⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩

/-- The same quarrel in the afternoon. -/
def park : Situation := { parkAtNight with night := false }

/-- By day, against čl. 7 st. 4 tač. g taken by its first words (every minor under 16): 250 to 1.000 KM, or 100 KM. -/
theorem conflict_day : GenuineConflict parentFine asIfOwn :=
  ⟨park,
    ⟨⟨⟨by decide, by decide, rfl, rfl⟩, by
      intro e he h
      simp [parentFine] at he
      subst he
      exact absurd h.2.1 (by decide)⟩, Norm.applies_of_no_exceptions rfl ⟨by decide, rfl, rfl, rfl⟩, by
      intro f h
      simp [Within, park, parkAtNight, Offence.least, Offence.most] at h
      omega⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩

/-! ## Where a fine honours both -/

/-- With mitigating circumstances one fine honours both: 100 KM. -/
theorem shared_if_mitigated : Within 300 1500 true 100 ∧ Within 100 100 true 100 := by
  constructor <;> simp [Within]

/-- For a child's offence under čl. 7 st. 3 the bands meet, for example at 400 KM. -/
theorem shared_for_graver_offence :
    Within 300 1500 false 400 ∧ Within (Offence.least .st3) (Offence.most .st3) false 400 := by
  constructor <;> simp [Within, Offence.least, Offence.most]

/-! ## The readings not taken -/

/-- The fines if the neglect and the child's offence attributed to the parent are two misdemeanours (ZP čl. 24: one fine fixed for each). -/
structure TwoFines where
  neglect : Nat
  attributed : Nat

def neglectAlone : Norm Situation TwoFines :=
  { source := parentFineNight.source, enacted := parentFineNight.enacted, scope := parentFineNight.scope
    deontic := .duty fun s f => Within 300 1500 s.mitigated f.neglect }

def attributedAlone : Norm Situation TwoFines :=
  { source := asIfOwn.source, enacted := asIfOwn.enacted, scope := asIfOwn.scope, overrides := clause
    deontic := .duty fun s f => Within s.offence.least s.offence.most s.mitigated f.attributed }

/-- If they are two misdemeanours, each band bounds its own fine and nothing collides. -/
theorem no_collision_if_two : ¬ GenuineConflict neglectAlone attributedAlone := by
  intro ⟨s, ⟨_, _, h⟩, _⟩
  refine h ⟨300, s.offence.least⟩ ⟨Or.inl ⟨(by decide : 300 ≤ 300), (by decide : 300 ≤ 1500)⟩, Or.inl ⟨Nat.le_refl _, ?_⟩⟩
  cases s.offence <;> decide

/-- An item kept to minors from 14 up (ZP čl. 40 st. 8). -/
def fromFourteen (n : Norm Situation Nat) : Norm Situation Nat :=
  { n with scope := fun s => n.scope s ∧ 14 ≤ s.age }

theorem no_collision_if_older_minors_only : ¬ GenuineConflict (fromFourteen parentFineNight) asIfOwn :=
  fun ⟨_, ⟨ha, hb, _⟩, _⟩ => Nat.not_lt.mpr ha.1.2 hb.1.1

theorem no_collision_by_day_if_older_minors_only : ¬ GenuineConflict (fromFourteen parentFine) asIfOwn :=
  fun ⟨_, ⟨ha, hb, _⟩, _⟩ => Nat.not_lt.mpr ha.1.2 hb.1.1

end BihLaw.Findings.Bih2909
