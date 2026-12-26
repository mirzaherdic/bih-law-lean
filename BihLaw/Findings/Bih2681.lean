import BihLaw.Defeasible

/-!
# BIH-2681: Civil servant in Tuzlanski kanton charged with an offence in office punishable by up to five years: must be suspended at once when criminal proceedings start (Закон о државној служби у Тузланском кантону čl. 65 st. 1 tač. a) vs consequences of proceedings begin only with the convicting judgment (FBiH Zakon o krivičnom postupku čl. 19)

Formalized in MH-1949, on the model of BIH-2146. Cantonal act: Закон о државној служби у Тузланском кантону (Službene novine Tuzlanskog kantona 11/24
– prečišćeni tekst). Federal act: Zakon o krivičnom postupku Federacije Bosne i Hercegovine ("ZKP", Službene novine Federacije BiH 35/03, 37/03
(ispr.), 56/03 (ispr.), 78/04, 28/05, 55/06, 27/07, 53/07, 9/09, 12/10, 8/13, 59/14, 74/20), an unofficial consolidation in `corpus/`.

* čl. 65 st. 1 (heading: 'Превентивна суспензија по основу кривичног поступка'): 'Руководилац органа државне службе дужан је државног службеника одмах
  суспендовати ако се: а) против државног службеника покрене кривични поступак за кривично дјело почињено у обављању службене дужности или/и б)
  државни службеник налази у притвору.'
* čl. 65 st. 2: the head *may* suspend a) where the offence is punishable by at least five years, b) during an investigation where the servant could
  influence witnesses or hide evidence, c) where caught in the act, d) where 'постоје озбиљни разлози који указују на извршење кривичног дјела', e)
  for other reasons the head finds founded.
* čl. 65 st. 4: 'Суспензија траје до окончања истраге односно кривичног поступка.' čl. 67 st. 1: half of the basic pay is left. čl. 66: suspension
  because of disciplinary proceedings, where staying at work could harm the service.
* ZKP čl. 19 ('Posljedice pokretanja postupka'): 'Kad je propisano da pokretanje krivičnog postupka ima za posljedicu ograničenje određenih prava, ove
  posljedice, ako ovim zakonom nije drugačije određeno, nastupaju potvrđivanjem optužnice. Ako se radi o krivičnim djelima s propisanom kaznom zatvora
  do pet godina ili novčanom kaznom kao glavnom kaznom, ove posljedice nastupaju od dana kad je donesena osuđujuća presuda, bez obzira na to je li
  postala pravomoćna.'
* ZKP čl. 2 st. 2: before a final judgment the rights of the accused may be limited 'samo pod uvjetima koje propisuje ovaj zakon'.

**Is the suspension a 'posljedica pokretanja postupka'?** Yes, as decided for BIH-2146, 2147 and 2148: it follows from the state of the proceedings
alone, without weighing the interest of the service, and takes away the work and half of the basic pay (čl. 67 st. 1). On the reading **not** taken, a
measure of the service outside čl. 19, nothing collides (`no_conflict_if_service_measure`).

**The power to suspend on the offence itself** (čl. 65 st. 2 tač. c and d). A confirmed indictment rests on evidence of a well-founded suspicion (ZKP
čl. 241 st. 1, čl. 243 st. 3), so this ground is as a rule given in every case of the finding, and the witness has it. Is such a suspension outside
čl. 19? No (`offenceGroundToo`). The article is headed 'по основу кривичног поступка', st. 4 ends every suspension under it with the investigation or
the proceedings, and tač. d asks for no harm to the service: during the proceedings its serious reasons are those of the charge. This does not depart
from BIH-2146, whose suspicion ground also asks for harm to the service. On the other reading the head can honour both laws by naming this ground
(`no_collision_if_offence_ground_outside`), and only a case without it collides (`conflict_without_offence_ground`).

**Other grounds.** Three grounds rest on an assessment of something besides the charge: danger for witnesses or evidence (st. 2 tač. b), other founded
reasons (st. 2 tač. e), and disciplinary proceedings with harm to the service (čl. 66). They are counted here, in favour of the law, as outside čl.
19: a suspension on one of them honours both laws (`no_collision_with_other_ground`), and the witness has none. The proceedings themselves are no
'other' reason in the sense of tač. e.

**'Ako ovim zakonom nije drugačije određeno'**: detention and the court's ban on official duties (ZKP čl. 140a st. 1 tač. a) are written as an
exception of čl. 19.

**Priority.** Two legal orders and no clause of either act on the other: neither the later nor the more special law settles the pair.
-/

namespace BihLaw.Findings.Bih2681

/-- A civil servant to whom the cantonal act applies, and the state of criminal proceedings before the courts of the Federation (under the ZKP). -/
structure Servant where
  /-- criminal proceedings are started -/
  started : Bool
  indictmentConfirmed : Bool
  /-- the convicting judgment is given, final or not -/
  convicted : Bool
  /-- the longest prison term prescribed for the offence, in years; 0 where a fine is the only main punishment -/
  maxPrisonYears : Nat
  /-- the offence was committed in performing the official duty -/
  inOffice : Bool
  detained : Bool
  /-- banned by the court from official duties (ZKP) -/
  restrictedByCourt : Bool
  /-- evidence or serious reasons point to the offence, or the servant was caught in it (čl. 65 st. 2 tač. c and d) -/
  offenceGround : Bool
  /-- a ground outside the criminal charge is given (see "Other grounds") -/
  otherGround : Bool
  deriving Repr

/-- What the head of the body decides. -/
inductive Decision where
  | noSuspension
  /-- because of the criminal proceedings -/
  | becauseOfProceedings
  /-- because of the evidence of the offence (čl. 65 st. 2 tač. c and d) -/
  | onOffenceGround
  | onOtherGround
  deriving DecidableEq, Repr

def cantonalSource : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law, act := "Закон о државној служби у Тузланском кантону",
    gazette := "Službene novine Tuzlanskog kantona 11/24 – prečišćeni tekst", article := "čl. 65 st. 1 tač. a" }

def zkp (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o krivičnom postupku Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 35/03, 37/03 (ispr.), 56/03 (ispr.), 78/04, 28/05, 55/06, 27/07, 53/07, 9/09, 12/10, 8/13, 59/14, 74/20", article }

/-- čl. 65 st. 1 tač. a (quoted above). Conditions: criminal proceedings are started, for an offence in performing the duty. Compliant: the servant is
suspended, because of the proceedings or on another ground that is given. -/
def suspend : Norm Servant Decision :=
  { source := cantonalSource
    scope := fun s => s.started = true ∧ s.inOffice = true
    deontic := .duty fun s d => d = .becauseOfProceedings ∨ (d = .onOffenceGround ∧ s.offenceGround = true) ∨ (d = .onOtherGround ∧ s.otherGround = true) }

/-- ZKP čl. 19: when consequences of the proceedings have begun. Up to five years or a fine: with the convicting judgment. Otherwise: with the
confirmation of the indictment. -/
def begun (s : Servant) : Bool :=
  if s.maxPrisonYears ≤ 5 then s.convicted else s.indictmentConfirmed

/-- 'Ako ovim zakonom nije drugačije određeno': detention, and the ban of čl. 140a. -/
def otherwiseInZkp : Exception Servant :=
  { source := zkp "čl. 140a st. 1 tač. a", holds := fun s => s.detained = true ∨ s.restrictedByCourt = true }

/-- ZKP čl. 19 (quoted above). Conditions: a limitation of rights is prescribed as a consequence of the proceedings (the readings are parameters); its
time has not come. Compliant: no suspension because of the proceedings, nor, if that ground belongs to them, because of the evidence of the offence.
-/
def notBefore (isConsequence offenceGroundToo : Prop) : Norm Servant Decision :=
  { source := zkp "čl. 19"
    scope := fun s => isConsequence ∧ begun s = false
    exceptions := [otherwiseInZkp]
    deontic := .duty fun _ d => d ≠ .becauseOfProceedings ∧ (offenceGroundToo → d ≠ .onOffenceGround) }

theorem unsettled (r o : Prop) : ¬ Settled suspend (notBefore r o) ∧ ¬ Settled (notBefore r o) suspend :=
  unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)

/-- Every case in which the duty applies, the time of čl. 19 has not come, no court measure is in force and no other ground is given (a ground in
the offence itself only on the reading that it belongs to the proceedings). -/
theorem collision (o : Prop) (s : Servant) (hs : suspend.scope s) (hb : begun s = false) (hd : s.detained = false)
    (hr : s.restrictedByCourt = false) (hg : s.otherGround = false) (ho : s.offenceGround = true → o) :
    Collide suspend (notBefore True o) s :=
  ⟨Norm.applies_of_no_exceptions rfl hs,
    ⟨⟨trivial, hb⟩, fun e he => by
      cases List.mem_singleton.1 he
      exact fun hx => hx.elim (fun h => Bool.false_ne_true (hd.symm.trans h)) (fun h => Bool.false_ne_true (hr.symm.trans h))⟩,
    fun _ ⟨h1, h2⟩ => h1.elim h2.1 fun h => h.elim (fun h => h2.2 (ho h.2) h.1) fun h => Bool.false_ne_true (hg.symm.trans h.2)⟩

def witness : Servant :=
  { started := true, indictmentConfirmed := true, convicted := false, maxPrisonYears := 5, inOffice := true,
    detained := false, restrictedByCourt := false, offenceGround := true, otherGround := false }

/-- The witness in words: the indictment of a civil servant (Tuzlanski kanton) for negligent work in office (Krivični zakon FBiH čl. 387 st. 1, 'od
tri mjeseca do pet godina') is confirmed. There is no detention, no ban by the court, no judgment and no ground of suspension outside the charge. The
cantonal law orders the suspension at once; under ZKP čl. 19 such a consequence begins only on the day of the convicting judgment. -/
theorem conflict : GenuineConflict suspend (notBefore True True) :=
  ⟨witness, collision True witness ⟨rfl, rfl⟩ rfl rfl rfl rfl (fun _ => trivial), unsettled True True⟩

/-! ## Controls -/

/-- The reading not taken, that a suspension on the evidence of the offence lies outside čl. 19: a case without that ground still collides. -/
theorem conflict_without_offence_ground : GenuineConflict suspend (notBefore True False) :=
  ⟨{ witness with offenceGround := false }, collision False _ ⟨rfl, rfl⟩ rfl rfl rfl rfl (fun h => Bool.false_ne_true h),
    unsettled True False⟩

/-- On that reading, where the ground is given, a suspension on it honours both laws. -/
theorem no_collision_if_offence_ground_outside (s : Servant) (h : s.offenceGround = true) :
    ¬ Collide suspend (notBefore True False) s :=
  fun ⟨_, _, hc⟩ => hc .onOffenceGround ⟨Or.inr (Or.inl ⟨rfl, h⟩), fun e => Decision.noConfusion e, fun f => f.elim⟩

/-- The reading not taken: the suspension is a measure of the service and no consequence in the sense of čl. 19. -/
theorem no_conflict_if_service_measure (o : Prop) : ¬ GenuineConflict suspend (notBefore False o) :=
  fun ⟨_, h, _⟩ => h.2.1.1.1

/-- Where another ground is given, a suspension on it honours both. -/
theorem no_collision_with_other_ground (s : Servant) (h : s.otherGround = true) : ¬ Collide suspend (notBefore True True) s :=
  fun ⟨_, _, hc⟩ => hc .onOtherGround ⟨Or.inr (Or.inr ⟨rfl, h⟩), fun e => Decision.noConfusion e, fun _ e => Decision.noConfusion e⟩

/-- Offences punishable by more than five years: once the indictment is confirmed the two laws agree. -/
theorem no_collision_heavier_confirmed (s : Servant) (hy : 5 < s.maxPrisonYears) (hi : s.indictmentConfirmed = true) :
    ¬ Collide suspend (notBefore True True) s := by
  intro ⟨_, hb, _⟩
  have h := hb.1.2
  simp [begun, Nat.not_le.2 hy, hi] at h

/-- A servant in detention: čl. 19 leaves the matter to the rules on detention. -/
theorem no_collision_in_detention (s : Servant) (h : s.detained = true) : ¬ Collide suspend (notBefore True True) s :=
  fun ⟨_, hb, _⟩ => hb.2 otherwiseInZkp (List.mem_singleton.2 rfl) (Or.inl h)

/-- A heavier offence before the indictment is confirmed, on the reading that proceedings can be started earlier: the first sentence of čl. 19 is
broken too. The witness of `conflict` does not need this reading. -/
theorem collision_heavier_before_indictment (s : Servant) (hs : suspend.scope s) (hy : 5 < s.maxPrisonYears)
    (hi : s.indictmentConfirmed = false) (hd : s.detained = false) (hr : s.restrictedByCourt = false) (hg : s.otherGround = false) :
    Collide suspend (notBefore True True) s :=
  collision True s hs (by simp [begun, Nat.not_le.2 hy, hi]) hd hr hg (fun _ => trivial)

end BihLaw.Findings.Bih2681
