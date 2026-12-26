import BihLaw.Defeasible

/-!
# BIH-2685: Civil servant in Županija Zapadnohercegovačka charged with an offence in office punishable by up to five years: must be suspended at once when criminal proceedings start (Zakon o državnim službenicima čl. 65 st. 1 tač. a) vs consequences of proceedings begin only with the convicting judgment (FBiH Zakon o krivičnom postupku čl. 19)

Formalized in MH-1949, on the model of BIH-2146. Cantonal act: Zakon o državnim službenicima u tijelima državne službe u Županiji Zapadnohercegovačkoj
(Narodne novine Županije Zapadnohercegovačke 16/08, 7/09, 8/12, 8/13). Federal act: Zakon o krivičnom postupku Federacije Bosne i Hercegovine ("ZKP",
Službene novine Federacije BiH 35/03, 37/03 (ispr.), 56/03 (ispr.), 78/04, 28/05, 55/06, 27/07, 53/07, 9/09, 12/10, 8/13, 59/14, 74/20), an unofficial
consolidation in `corpus/`.

* čl. 65 st. 1: 'Ako se pokrene kazneni postupak sukladno članku 64. ovog Zakona, rukovoditelj tijela državne službe, dužan je državnog službenika
  odmah suspendirati u slučaju: a) ako je protiv njega pokrenut kazneni postupak za kazneno djelo počinjeno u vršenju službene dužnosti, i/ili b) ako
  se državni službenik nalazi u pritvoru.'
* čl. 64 st. 1: 'U slučaju da se protiv državnog službenika pokrene kazneni postupak na temelju istih činjenica koje se razmatraju u stegovnom
  postupku, svi pokrenuti stegovni postupci protiv tog državnog službenika se suspendiraju.'
* čl. 65 st. 2: the head *may* suspend, also only 'ako se pokrene kazneni postupak', where the offence is punishable by at least five years or the
  servant was caught in it.
* čl. 65 st. 3 tač. a: 70 % of the pay is left. čl. 65a: a suspension that *may* be ordered because of disciplinary proceedings for a breach that may
  end the employment, where staying at work could harm the service (full pay).
* ZKP čl. 19 ('Posljedice pokretanja postupka'): 'Kad je propisano da pokretanje krivičnog postupka ima za posljedicu ograničenje određenih prava, ove
  posljedice, ako ovim zakonom nije drugačije određeno, nastupaju potvrđivanjem optužnice. Ako se radi o krivičnim djelima s propisanom kaznom zatvora
  do pet godina ili novčanom kaznom kao glavnom kaznom, ove posljedice nastupaju od dana kad je donesena osuđujuća presuda, bez obzira na to je li
  postala pravomoćna.'
* ZKP čl. 2 st. 2: before a final judgment the rights of the accused may be limited 'samo pod uvjetima koje propisuje ovaj zakon'.

**Is the suspension a 'posljedica pokretanja postupka'?** Yes, as decided for BIH-2146, 2147 and 2148: it follows from the state of the proceedings
alone, without weighing the interest of the service, and takes away the work and 30 % of the pay (čl. 65 st. 3 tač. a). On the reading **not** taken,
a measure of the service outside čl. 19, nothing collides (`no_conflict_if_service_measure`).

**Other grounds.** 'Sukladno članku 64.' limits the duty to criminal proceedings on the facts considered in disciplinary proceedings
(`sameFactsInDisciplinary`), so such proceedings exist in the witness, halted under čl. 64 st. 1. Čl. 65a gives a ground of its own only where staying
at work could also harm the service. A suspension on it honours both laws (`no_collision_with_other_ground`), so in the witness that harm is not
given. That the breach cannot end the employment is no safe way out: čl. 63 st. 2 lays the dismissal down for every serious breach, careless work
among them (čl. 61 st. 4 tač. a). The powers of čl. 65 st. 2 need started criminal proceedings themselves and count as suspensions because of them.

**'Ako ovim zakonom nije drugačije određeno'**: detention and the court's ban on official duties (ZKP čl. 140a st. 1 tač. a) are written as an
exception of čl. 19.

**Priority.** Two legal orders and no clause of either act on the other: neither the later nor the more special law settles the pair.
-/

namespace BihLaw.Findings.Bih2685

/-- A civil servant to whom the cantonal act applies, and the state of criminal proceedings before the courts of the Federation (under the ZKP). -/
structure Servant where
  /-- criminal proceedings are started and still run -/
  started : Bool
  indictmentConfirmed : Bool
  /-- the convicting judgment is given, final or not -/
  convicted : Bool
  /-- the longest prison term prescribed for the offence, in years; 0 where a fine is the only main punishment -/
  maxPrisonYears : Nat
  /-- the offence was committed in performing the official duty -/
  inOffice : Bool
  /-- the facts are also considered in disciplinary proceedings (čl. 64 st. 1) -/
  sameFactsInDisciplinary : Bool
  detained : Bool
  /-- banned by the court from official duties (ZKP) -/
  restrictedByCourt : Bool
  /-- a ground outside the criminal charge is given (see "Other grounds") -/
  otherGround : Bool
  deriving Repr

/-- What the head of the body decides. -/
inductive Decision where
  | noSuspension
  /-- because of the criminal proceedings -/
  | becauseOfProceedings
  | onOtherGround
  deriving DecidableEq, Repr

def cantonalSource : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o državnim službenicima u tijelima državne službe u Županiji Zapadnohercegovačkoj",
    gazette := "Narodne novine Županije Zapadnohercegovačke 16/08, 7/09, 8/12, 8/13", article := "čl. 65 st. 1 tač. a" }

def zkp (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o krivičnom postupku Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 35/03, 37/03 (ispr.), 56/03 (ispr.), 78/04, 28/05, 55/06, 27/07, 53/07, 9/09, 12/10, 8/13, 59/14, 74/20", article }

/-- čl. 65 st. 1 tač. a (quoted above). Conditions: criminal proceedings are started, on facts considered in disciplinary proceedings (čl. 64), for an
offence in performing the duty. Compliant: the servant is suspended, because of the proceedings or on another ground that is given. -/
def suspend : Norm Servant Decision :=
  { source := cantonalSource
    scope := fun s => s.started = true ∧ s.sameFactsInDisciplinary = true ∧ s.inOffice = true
    deontic := .duty fun s d => d = .becauseOfProceedings ∨ (d = .onOtherGround ∧ s.otherGround = true) }

/-- ZKP čl. 19: when consequences of the proceedings have begun. Up to five years or a fine: with the convicting judgment. Otherwise: with the
confirmation of the indictment. -/
def begun (s : Servant) : Bool :=
  if s.maxPrisonYears ≤ 5 then s.convicted else s.indictmentConfirmed

/-- 'Ako ovim zakonom nije drugačije određeno': detention, and the ban of čl. 140a. -/
def otherwiseInZkp : Exception Servant :=
  { source := zkp "čl. 140a st. 1 tač. a", holds := fun s => s.detained = true ∨ s.restrictedByCourt = true }

/-- ZKP čl. 19 (quoted above). Conditions: a limitation of rights is prescribed as a consequence of the proceedings (the readings are parameters); its
time has not come. Compliant: no suspension because of the proceedings. -/
def notBefore (isConsequence : Prop) : Norm Servant Decision :=
  { source := zkp "čl. 19"
    scope := fun s => isConsequence ∧ begun s = false
    exceptions := [otherwiseInZkp]
    deontic := .duty fun _ d => d ≠ .becauseOfProceedings }

theorem unsettled (r : Prop) : ¬ Settled suspend (notBefore r) ∧ ¬ Settled (notBefore r) suspend :=
  unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)

/-- Every case in which the duty applies, the time of čl. 19 has not come, no court measure is in force and no other ground is given. -/
theorem collision (s : Servant) (hs : suspend.scope s) (hb : begun s = false) (hd : s.detained = false)
    (hr : s.restrictedByCourt = false) (hg : s.otherGround = false) :
    Collide suspend (notBefore True) s :=
  ⟨Norm.applies_of_no_exceptions rfl hs,
    ⟨⟨trivial, hb⟩, fun e he => by
      cases List.mem_singleton.1 he
      exact fun hx => hx.elim (fun h => Bool.false_ne_true (hd.symm.trans h)) (fun h => Bool.false_ne_true (hr.symm.trans h))⟩,
    fun _ ⟨h1, h2⟩ => h1.elim h2 fun h => Bool.false_ne_true (hg.symm.trans h.2)⟩

def witness : Servant :=
  { started := true, indictmentConfirmed := true, convicted := false, maxPrisonYears := 5, inOffice := true, sameFactsInDisciplinary := true,
    detained := false, restrictedByCourt := false, otherGround := false }

/-- The witness in words: the indictment of a civil servant (Županija Zapadnohercegovačka) for negligent work in office (Krivični zakon FBiH čl. 387
st. 1, 'od tri mjeseca do pet godina') is confirmed. There is no detention, no ban by the court, no judgment and no ground of suspension outside the
charge. Disciplinary proceedings on the same facts are halted, and staying at work would not harm the service. The cantonal law orders the suspension
at once; under ZKP čl. 19 such a consequence begins only on the day of the convicting judgment. -/
theorem conflict : GenuineConflict suspend (notBefore True) :=
  ⟨witness, collision witness ⟨rfl, rfl, rfl⟩ rfl rfl rfl rfl, unsettled True⟩

/-! ## Controls -/

/-- The reading not taken: the suspension is a measure of the service and no consequence in the sense of čl. 19. -/
theorem no_conflict_if_service_measure : ¬ GenuineConflict suspend (notBefore False) :=
  fun ⟨_, h, _⟩ => h.2.1.1.1

/-- Where another ground is given, a suspension on it honours both. -/
theorem no_collision_with_other_ground (s : Servant) (h : s.otherGround = true) : ¬ Collide suspend (notBefore True) s :=
  fun ⟨_, _, hc⟩ => hc .onOtherGround ⟨Or.inr ⟨rfl, h⟩, fun e => Decision.noConfusion e⟩

/-- Offences punishable by more than five years: once the indictment is confirmed the two laws agree. -/
theorem no_collision_heavier_confirmed (s : Servant) (hy : 5 < s.maxPrisonYears) (hi : s.indictmentConfirmed = true) :
    ¬ Collide suspend (notBefore True) s := by
  intro ⟨_, hb, _⟩
  have h := hb.1.2
  simp [begun, Nat.not_le.2 hy, hi] at h

/-- A servant in detention: čl. 19 leaves the matter to the rules on detention. -/
theorem no_collision_in_detention (s : Servant) (h : s.detained = true) : ¬ Collide suspend (notBefore True) s :=
  fun ⟨_, hb, _⟩ => hb.2 otherwiseInZkp (List.mem_singleton.2 rfl) (Or.inl h)

/-- A heavier offence before the indictment is confirmed, on the reading that proceedings can be started earlier: the first sentence of čl. 19 is
broken too. The witness of `conflict` does not need this reading. -/
theorem collision_heavier_before_indictment (s : Servant) (hs : suspend.scope s) (hy : 5 < s.maxPrisonYears)
    (hi : s.indictmentConfirmed = false) (hd : s.detained = false) (hr : s.restrictedByCourt = false) (hg : s.otherGround = false) :
    Collide suspend (notBefore True) s :=
  collision s hs (by simp [begun, Nat.not_le.2 hy, hi]) hd hr hg

end BihLaw.Findings.Bih2685
