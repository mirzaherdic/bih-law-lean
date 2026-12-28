import BihLaw.Defeasible

/-!
# BIH-2146: a police officer of Unsko-sanski kanton charged with an offence punishable by up to five years: mandatory suspension (čl. 114 st. 1) vs consequences of proceedings only from the convicting judgment (FBiH Zakon o krivičnom postupku čl. 19)

Formalized in MH-1591. Cantonal act: Zakon o policijskim službenicima Unsko-sanskog kantona (Službeni glasnik Unsko-sanskog kantona 27/24 – prečišćeni tekst). Federal act: Zakon o krivičnom postupku Federacije Bosne i Hercegovine ("ZKP",
Službene novine Federacije BiH 35/03, 37/03 (ispr.), 56/03 (ispr.), 78/04, 28/05, 55/06, 27/07, 53/07, 9/09, 12/10, 8/13, 59/14, 74/20), an unofficial consolidation in `corpus/`.

* čl. 114 st. 1: 'Policijski službenik će biti suspendiran iz policijskog organa ako je protiv njega pokrenut krivični postupak, odnosno ako je
  protiv njega potvrđena optužnica ili ako mu je određen pritvor i to u roku od 24 sata od momenta saznanja za postojanje navedenih okolnosti.'
* čl. 114 st. 2 and 3: a suspension that *may* be ordered on other grounds (disciplinary proceedings; suspicion of an offence or a serious breach where staying in service would harm it).
* ZKP čl. 19 ('Posljedice pokretanja postupka'): 'Kad je propisano da pokretanje krivičnog postupka ima za posljedicu ograničenje određenih
  prava, ove posljedice, ako ovim zakonom nije drugačije određeno, nastupaju potvrđivanjem optužnice. Ako se radi o krivičnim djelima s
  propisanom kaznom zatvora do pet godina ili novčanom kaznom kao glavnom kaznom, ove posljedice nastupaju od dana kad je donesena osuđujuća
  presuda, bez obzira na to je li postala pravomoćna.'
* ZKP čl. 2 st. 2: 'Prije donošenja pravomoćne presude osumnjičeni, odnosno optuženi može biti ograničen u svojoj slobodi i drugim pravima, samo
  pod uvjetima koje propisuje ovaj zakon.'

**Is the suspension a 'posljedica pokretanja postupka'?** Decided once for BIH-2146, 2147 and 2148: yes. Čl. 19 speaks of any provision that
attaches a limitation of rights to the proceedings ('kad je propisano'), whatever act holds it and whatever the measure is called. Here the
suspension follows from the state of the proceedings alone, without an assessment of the service's interest, lasts until they end (čl. 114 st. 6, 'ovisno po kojem osnovu je suspenzija određena') and
takes away the work, the weapon and badge and part of the pay (čl. 114a, čl. 115 st. 1: 70 % or 85 % of the pay is left). Its first alternative even uses the words of čl. 19, 'pokrenut krivični postupak'. The confirmed indictment is the very moment at which čl. 19 lets
such consequences begin, for heavier offences only. On the reading **not** taken, a measure of the service outside čl. 19, nothing collides
(`no_conflict_if_service_measure`).

**Other grounds.** Čl. 19 does not touch a suspension on suspicion with harm to the service, or for disciplinary proceedings. The duty below counts
as met also by such a suspension where its ground is given (`otherGround`), and then nothing collides (`no_collision_with_other_ground`). The
witness has no such ground.

**'Ako ovim zakonom nije drugačije određeno'**: detention and the court's ban on official duties (ZKP čl. 140a st. 1 tač. a) are written as an
exception of čl. 19.

**Priority.** Two legal orders and no clause of either act on the other: neither the later nor the more special law settles the pair.
-/

namespace BihLaw.Findings.Bih2146

/-- An officer and the state of the criminal proceedings. -/
structure Officer where
  /-- criminal proceedings are started ('pokrenut') -/
  started : Bool
  indictmentConfirmed : Bool
  /-- the convicting judgment is given, final or not -/
  convicted : Bool
  /-- the longest prison term prescribed for the offence, in years; 0 where a fine is the only main punishment -/
  maxPrisonYears : Nat
  /-- detained, or banned by the court from official duties (ZKP) -/
  restrictedByCourt : Bool
  detained : Bool
  /-- a ground of čl. 114 st. 2 and 3 is given -/
  otherGround : Bool
  /-- the 24 hours from learning of the circumstances have run out (added in MH-1926) -/
  dayPassed : Bool
  deriving Repr

/-- What the head of the police decides. -/
inductive Decision where
  | noSuspension
  /-- under čl. 114 st. 1, because of the proceedings -/
  | becauseOfProceedings
  /-- under čl. 114 st. 2 and 3 -/
  | onOtherGround
  deriving DecidableEq, Repr

def cantonalSource : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law, act := "Zakon o policijskim službenicima Unsko-sanskog kantona",
    gazette := "Službeni glasnik Unsko-sanskog kantona 27/24 – prečišćeni tekst", article := "čl. 114 st. 1" }

def zkp (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o krivičnom postupku Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 35/03, 37/03 (ispr.), 56/03 (ispr.), 78/04, 28/05, 55/06, 27/07, 53/07, 9/09, 12/10, 8/13, 59/14, 74/20", article }

/-- čl. 114 st. 1 (quoted above). Conditions: proceedings started, or the indictment confirmed, or detention ordered; the 24 hours have run out. Compliant: the officer is suspended, because of the proceedings or on another ground
that is given. -/
def suspend : Norm Officer Decision :=
  { source := cantonalSource
    scope := fun s => (s.started = true ∨ s.indictmentConfirmed = true ∨ s.detained = true) ∧ s.dayPassed = true
    deontic := .duty fun s d => d = .becauseOfProceedings ∨ (d = .onOtherGround ∧ s.otherGround = true) }

/-- ZKP čl. 19: when consequences of the proceedings have begun. Up to five years or a fine: with the convicting judgment. Otherwise: with the
confirmation of the indictment. -/
def begun (s : Officer) : Bool :=
  if s.maxPrisonYears ≤ 5 then s.convicted else s.indictmentConfirmed

/-- 'Ako ovim zakonom nije drugačije određeno'. -/
def otherwiseInZkp : Exception Officer :=
  { source := zkp "čl. 140a st. 1 tač. a", holds := fun s => s.detained = true ∨ s.restrictedByCourt = true }

/-- ZKP čl. 19 (quoted above). Conditions: a limitation of rights is prescribed as a consequence of the proceedings (`isConsequence`, the reading of
the suspension); its time has not come. Compliant: the officer is not suspended because of the proceedings. -/
def notBefore (isConsequence : Prop) : Norm Officer Decision :=
  { source := zkp "čl. 19"
    scope := fun s => isConsequence ∧ begun s = false
    exceptions := [otherwiseInZkp]
    deontic := .duty fun _ d => d ≠ .becauseOfProceedings }

def witness : Officer :=
  { started := true, indictmentConfirmed := true, convicted := false, maxPrisonYears := 3, restrictedByCourt := false, detained := false,
    otherGround := false, dayPassed := true }

theorem unsettled (r : Prop) : ¬ Settled suspend (notBefore r) ∧ ¬ Settled (notBefore r) suspend :=
  unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)

/-- The witness in words: the indictment of an officer of the canton for an offence punishable by up to three years is confirmed, and the police have known it for a day. There is no detention, no ban by the court, no judgment, no disciplinary proceedings and no harm to the
service. The cantonal law orders the suspension; under ZKP čl. 19 such a consequence begins only on the day of the convicting judgment. -/
theorem conflict : GenuineConflict suspend (notBefore True) :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨Or.inl rfl, rfl⟩,
      ⟨⟨trivial, rfl⟩, fun e he => by
        cases List.mem_singleton.1 he
        exact fun hx => hx.elim Bool.false_ne_true Bool.false_ne_true⟩,
      fun _ ⟨hs, hn⟩ => hs.elim hn fun h => Bool.false_ne_true h.2⟩,
    unsettled True⟩

/-! ## Controls -/

/-- The reading not taken: the suspension is a measure of the service and no consequence in the sense of čl. 19. -/
theorem no_conflict_if_service_measure : ¬ GenuineConflict suspend (notBefore False) :=
  fun ⟨_, h, _⟩ => h.2.1.1.1

/-- Where another ground is given, a suspension on it honours both. -/
theorem no_collision_with_other_ground (s : Officer) (h : s.otherGround = true) : ¬ Collide suspend (notBefore True) s :=
  fun ⟨_, _, hc⟩ => hc .onOtherGround ⟨Or.inr ⟨rfl, h⟩, fun e => Decision.noConfusion e⟩

/-- Offences punishable by more than five years: once the indictment is confirmed the two laws agree. -/
theorem no_collision_heavier_confirmed (s : Officer) (hy : 5 < s.maxPrisonYears) (hi : s.indictmentConfirmed = true) :
    ¬ Collide suspend (notBefore True) s := by
  intro ⟨_, hb, _⟩
  have h := hb.1.2
  simp [begun, Nat.not_le.2 hy, hi] at h

/-- An officer in detention: čl. 19 leaves the matter to the rules on detention. -/
theorem no_collision_in_detention (s : Officer) (h : s.detained = true) : ¬ Collide suspend (notBefore True) s :=
  fun ⟨_, hb, _⟩ => hb.2 otherwiseInZkp (List.mem_singleton.2 rfl) (Or.inl h)

/-- A heavier offence before the indictment is confirmed, on the reading that proceedings can be 'pokrenut' earlier: the first alternative of čl. 114
st. 1 then collides with the first sentence of čl. 19 too. The witness of `conflict` does not need this reading. -/
theorem collision_heavier_before_indictment (s : Officer) (hs : s.started = true) (hy : 5 < s.maxPrisonYears)
    (hi : s.indictmentConfirmed = false) (hd : s.detained = false) (hr : s.restrictedByCourt = false) (ho : s.otherGround = false)
    (h24 : s.dayPassed = true) :
    Collide suspend (notBefore True) s :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨Or.inl hs, h24⟩,
    ⟨⟨trivial, by simp [begun, Nat.not_le.2 hy, hi]⟩, fun e he => by
      cases List.mem_singleton.1 he
      exact fun hx => hx.elim (fun h => Bool.false_ne_true (hd.symm.trans h)) (fun h => Bool.false_ne_true (hr.symm.trans h))⟩,
    fun _ ⟨h1, h2⟩ => h1.elim h2 fun h => Bool.false_ne_true (ho.symm.trans h.2)⟩

end BihLaw.Findings.Bih2146
