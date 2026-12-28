import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2798: the parent of a child under 14 who joins a fight in public: 300 to 700 KM (USK čl. 7 st. 1 tač. 37, čl. 12 st. 3) vs the fine for the child's own offence, 500 to 1.200 KM (FBiH Zakon o prekršajima čl. 40 st. 7 with USK čl. 12 st. 5)

Formalized in MH-2682.

**The cantonal law** ("USK"): Zakon o javnom redu i miru, Službeni glasnik Unsko-sanskog kantona 15/10 of 30. 9. 2010, in force on the eighth day after
publication (čl. 20); no amendment found.
* čl. 7 st. 1: 'Prekršaj protiv javnog reda i mira čini : … 2. Ko na javnom mjestu narušava javni red i mir učestvovanjem u tuči, zlostavljanjem ili
  fizičkim napadom ili ko izazove tuču, zlostavljanje ili fizički napad na drugo lice, … 37. Roditelj, usvojitelj ili staratelj maloljetnika koji je
  učinio prekršaj protiv javnog reda i mira propisan ovim zakonom, ako je izvršenje prekršaja posljedica njihovog propuštanja dužnog staranja o
  maloljetniku, a u mogućnosti su da takav nadzor vrše'.
* čl. 12: 'Izvršilac će se kazniti: … (3) Za prekršaj iz člana 7. stav (1) tačka 4, 7, 8, 9, 10, 11, 16, 17, 18, 24, 26, 31, 32, 37. i 38. novčanom
  kaznom od 300 do 700 KM. … (5) Za prekršaj iz člana 7. stav (1) tačke 2, 5, 6, 13, 15, 19, 23. i 30. novčanom kaznom od 500 do 1.200 KM.'
* čl. 6 tač. d: taking part in a fight is such an offence only where it is not the crime of čl. 174 of the Krivični zakon FBiH. The witness is a scuffle.
* čl. 7 st. 1 tač. 35 and 36 (a minor found in public at night without supervision) are other breaches; the witness is in the afternoon.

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

**What collides.** The bands meet from 500 to 700 KM, so a court can honour both. What one law lets it impose the other forbids: 1.000 KM is within the
band ZP čl. 40 st. 7 sends to and above the ceiling of čl. 12 st. 3 (`conflict`); 300 KM is within čl. 12 st. 3 and below the floor of the other
(`conflict_floor`). Each band is therefore written once as a permission (the court may impose any fine in it) and once as a duty (and none outside it).

**'Maloljetnik'.** Everyone under 18, the child under 14 included: the USK itself says 'maloljetnika mlađeg od 16 godina' (tač. 35) and 'starijeg
maloljetnika (od 16 do 18)' (tač. 36), as ZP čl. 40 does ('maloljetnik koji nije navršio 14 godina'). `no_collision_if_older_minors_only` proves the
other reading: with the item kept to minors from 14 to 18, whom ZP čl. 40 st. 8 leaves to such laws, nothing collides.

**Priority.** Two legal orders: neither the later nor the special law prevails and no cantonal clause yields. In one order the ZP's rule would be the
narrower (under 14; supervision only) and would prevail. ZP čl. 113 st. 2 (`overrides`) has effect in the framework only within one order; a cantonal
law contrary to the ZP stays a finding (`docs/method/conflicts--fines-and-penalties.md`).

**Left out.** A reprimand (ZP čl. 27) in place of a fine needs circumstances that greatly lessen responsibility; the witness has none. A conditional
sentence (čl. 25) still fixes the fine.
-/

namespace BihLaw.Findings.Bih2798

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
  /-- Čl. 12 st. 1: items 1 (a quarrel), 14, 20, 21, 25, 29, 34 (36 is an offence of the carer). -/
  | st1
  /-- Čl. 12 st. 2: items 3, 22, 33 (35 is an offence of the carer). -/
  | st2
  /-- Čl. 12 st. 3: items 4, 7 to 11, 16 to 18, 24, 26, 31, 32, 38 (37 is an offence of the carer). -/
  | st3
  /-- Čl. 12 st. 4: items 12, 27, 28. -/
  | st4
  /-- Čl. 12 st. 5: items 2 (a fight), 5, 6, 13, 15, 19, 23, 30. -/
  | st5
  deriving Repr, DecidableEq

/-- The least fine laid down for the offence, in KM. -/
def Offence.least : Offence → Nat
  | .st1 => 100
  | .st2 => 200
  | .st3 => 300
  | .st4 => 400
  | .st5 => 500

/-- The greatest fine laid down for the offence, in KM. -/
def Offence.most : Offence → Nat
  | .st1 => 300
  | .st2 => 500
  | .st3 => 700
  | .st4 => 900
  | .st5 => 1200

/-- A misdemeanour court (or authorised body) dealing with the carer of a minor who committed an offence of the USK. -/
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
  { jurisdiction := .canton "Unsko-sanski", rank := .law, act := "Zakon o javnom redu i miru",
    gazette := "Službeni glasnik Unsko-sanskog kantona 15/10", article := article }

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

/-- USK čl. 7 st. 1 tač. 37 with čl. 12 st. 3 (quoted above), as a limit. Compliant: a fine of 300 to 700 KM. -/
def parentFine : Norm Situation Nat :=
  { source := cantonalSource "čl. 7 st. 1 tač. 37, čl. 12 st. 3"
    enacted := 20101008
    scope := neglectScope
    deontic := .duty fun s fine => Within 300 700 s.mitigated fine }

/-- The same provision as the power it gives: any fine of 300 to 700 KM. -/
def parentFineAllowed : Norm Situation Nat :=
  { parentFine with deontic := .permission fun s fine => Within 300 700 s.mitigated fine }

/-- ZP čl. 40 st. 7, as a limit. Compliant: the fine laid down for the offence the child committed ('kao da ga je sam učinio'). -/
def asIfOwn : Norm Situation Nat :=
  { source := federalSource "čl. 40 st. 7"
    enacted := 20140814
    scope := asIfOwnScope
    overrides := clause
    deontic := .duty fun s fine => Within s.offence.least s.offence.most s.mitigated fine }

/-- The same provision as the power it gives: any fine laid down for the offence the child committed. -/
def asIfOwnAllowed : Norm Situation Nat :=
  { asIfOwn with deontic := .permission fun s fine => Within s.offence.least s.offence.most s.mitigated fine }

/-- A girl of 13, left alone in the afternoon by a parent who could have watched her, joins a scuffle in the street; no mitigating circumstances. -/
def street : Situation :=
  { carer := .parent, age := 13, offence := .st5, failure := .supervision, couldSupervise := true, atFault := true, mitigated := false }

/-- The witness in words: the parent of the girl in the street is fined 1.000 KM. ZP čl. 40 st. 7 has the parent punished as if they had fought
themselves, which allows up to 1.200 KM; USK čl. 7 item 37 and čl. 12 st. 3 stop at 700 KM. -/
theorem conflict : GenuineConflict asIfOwnAllowed parentFine :=
  ⟨street,
    ⟨Norm.applies_of_no_exceptions rfl ⟨by decide, rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨by decide, by decide, rfl, rfl⟩,
      1000, by simp [Within, street, Offence.least, Offence.most], by simp [Within, street]⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩

/-- The other end: 300 KM, which the canton's item allows, is below the least fine for the child's offence. -/
theorem conflict_floor : GenuineConflict parentFineAllowed asIfOwn :=
  ⟨street,
    ⟨Norm.applies_of_no_exceptions rfl ⟨by decide, by decide, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨by decide, rfl, rfl, rfl⟩,
      300, by simp [Within, street], by simp [Within, street, Offence.least, Offence.most]⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩

/-- Mitigation lowers a floor and lifts no ceiling: 1.000 KM stays above the canton's band and within the other. -/
theorem ceiling_despite_mitigation : Within 500 1200 true 1000 ∧ ¬ Within 300 700 true 1000 := by
  constructor <;> simp [Within]

/-! ## Where a fine honours both -/

/-- For every offence of the child some fine honours both; so no two duties collide. -/
theorem shared_fine : ¬ GenuineConflict parentFine asIfOwn := by
  intro ⟨s, ⟨_, _, h⟩, _⟩
  cases ho : s.offence
  · exact h 300 ⟨Or.inl (by decide), Or.inl (by rw [ho]; decide)⟩
  all_goals exact h 500 ⟨Or.inl (by decide), Or.inl (by rw [ho]; decide)⟩

/-! ## The readings not taken -/

/-- The misdemeanour a fine is fixed for, if there are two (ZP čl. 24: one fine fixed for each). -/
inductive Misdemeanour where
  | neglect
  | attributed
  deriving Repr, DecidableEq

/-- A fine fixed for one of the two misdemeanours. -/
structure FixedFine where
  forWhat : Misdemeanour
  amount : Nat

def neglectAlone : Norm Situation FixedFine :=
  { source := parentFine.source, enacted := parentFine.enacted, scope := neglectScope
    deontic := .duty fun s f => f.forWhat = .neglect → Within 300 700 s.mitigated f.amount }

def neglectAloneAllowed : Norm Situation FixedFine :=
  { neglectAlone with deontic := .permission fun s f => f.forWhat = .neglect ∧ Within 300 700 s.mitigated f.amount }

def attributedAlone : Norm Situation FixedFine :=
  { source := asIfOwn.source, enacted := asIfOwn.enacted, scope := asIfOwnScope, overrides := clause
    deontic := .duty fun s f => f.forWhat = .attributed → Within s.offence.least s.offence.most s.mitigated f.amount }

def attributedAloneAllowed : Norm Situation FixedFine :=
  { attributedAlone with
    deontic := .permission fun s f => f.forWhat = .attributed ∧ Within s.offence.least s.offence.most s.mitigated f.amount }

/-- If they are two misdemeanours, each band bounds its own fine and nothing collides, at the ceiling or at the floor. -/
theorem no_collision_if_two :
    ¬ GenuineConflict attributedAloneAllowed neglectAlone ∧ ¬ GenuineConflict neglectAloneAllowed attributedAlone := by
  constructor
  · intro ⟨_, ⟨_, _, _, hp, hd⟩, _⟩
    exact hd fun h => Misdemeanour.noConfusion (hp.1.symm.trans h)
  · intro ⟨_, ⟨_, _, _, hp, hd⟩, _⟩
    exact hd fun h => Misdemeanour.noConfusion (hp.1.symm.trans h)

/-- The item kept to minors from 14 to 18 (ZP čl. 40 st. 8). -/
def olderMinorsOnly : Norm Situation Nat :=
  { parentFine with scope := fun s => neglectScope s ∧ 14 ≤ s.age }

theorem no_collision_if_older_minors_only : ¬ GenuineConflict asIfOwnAllowed olderMinorsOnly :=
  fun ⟨_, ⟨ha, hb, _⟩, _⟩ => Nat.not_lt.mpr hb.1.2 ha.1.1

end BihLaw.Findings.Bih2798
