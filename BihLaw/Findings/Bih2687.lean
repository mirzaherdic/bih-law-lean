import BihLaw.Defeasible

/-!
# BIH-2687: the public attorney of Županija Posavska or a deputy charged with an offence punishable by up to five years: mandatory removal from the service (Zakon o pravobraniteljstvu čl. 26 st. 2) vs consequences of proceedings only from the convicting judgment (FBiH Zakon o krivičnom postupku čl. 19)

Formalized in MH-1950 on the model of BIH-2146. Cantonal act: Zakon o pravobraniteljstvu (Narodne novine Županije Posavske 4/21, 11/25). Federal act: Zakon o krivičnom postupku Federacije Bosne i
Hercegovine ("ZKP", Službene novine Federacije BiH 35/03 to 74/20), an unofficial consolidation in `corpus/`.

* čl. 26 st. 2: 'Pravobranitelj odnosno njegov zamjenik bit će udaljen od obavljanja službe ako je protiv njega pokrenut kazneni postupak ili postupak smjenjivanja od obavljanja dužnosti.'
  (St. 1, detention, is a duty of its own, left out here.)
* čl. 26 st. 3 and 4: the Prime Minister, the mayor or the head of the municipality takes the decision. St. 5: 'U slučaju udaljenja od obavljanja službe pravobranitelj odnosno njegov zamjenik ima
  pravo na puni iznos plaće do okončanja postupka.'
* čl. 25 st. 1: the dismissal procedure starts on a final conviction, a serious breach of the service or its repute, lack of skill or results, or lasting unfitness.
* ZKP čl. 19 ('Posljedice pokretanja postupka'): 'Kad je propisano da pokretanje krivičnog postupka ima za posljedicu ograničenje određenih
  prava, ove posljedice, ako ovim zakonom nije drugačije određeno, nastupaju potvrđivanjem optužnice. Ako se radi o krivičnim djelima s
  propisanom kaznom zatvora do pet godina ili novčanom kaznom kao glavnom kaznom, ove posljedice nastupaju od dana kad je donesena osuđujuća
  presuda, bez obzira na to je li postala pravomoćna.'
* ZKP čl. 2 st. 2: 'Prije donošenja pravomoćne presude osumnjičeni, odnosno optuženi može biti ograničen u svojoj slobodi i drugim pravima, samo
  pod uvjetima koje propisuje ovaj zakon.'

**Is the removal a 'posljedica pokretanja postupka'?** Yes, as decided for BIH-2146 to 2148: it follows from the state of the proceedings alone, without an assessment of the service's
interest, and lasts until they end. The provision even uses the words of čl. 19, 'pokrenut kazneni postupak'.

**When the removal begins** (cross-check, MH-2337). St. 2 names no day and does not say 'odmah'. Čl. 19 is written for rules of just this kind and gives the day, so st. 2 can also be read with it: removed,
but from the convicting judgment. Then nothing collides (`Bih2687CrossCheck.no_collision_if_zkp_sets_the_day`). `conflict` rests on the other reading, that st. 2 applies from the start of the proceedings.

**Full pay.** Unlike in BIH-2146 to 2148 the attorney loses no pay. Čl. 19 asks for a 'ograničenje određenih prava', not for a loss of money: the attorney may not perform the office. The ZKP itself
treats a ban on official duties as a restriction of the accused, which a court orders where the circumstances call for it (čl. 140a st. 1 tač. a). This makes the finding somewhat weaker than the others. On the reading **not** taken (no
limitation of rights because the pay is kept, or a measure of the service outside čl. 19) nothing collides (`no_conflict_if_no_limitation`).

**Other grounds.** The dismissal procedure is the second alternative of st. 2 itself. Where it runs, a removal because of it honours both laws (`no_collision_with_dismissal_procedure`). In the witness it does not run: a charge is no ground of čl. 25, a
conviction must be final, and a light injury in private life is not taken as a serious breach of the service or its repute.

**'Ako ovim zakonom nije drugačije određeno'**: detention and the court's ban on official duties (ZKP čl. 140a st. 1 tač. a) are written as an exception of čl. 19.

**Priority.** Two legal orders and no clause of either act on the other: neither the later nor the more special law settles the pair.
-/

namespace BihLaw.Findings.Bih2687

/-- A public attorney (cantonal, city or municipal) or a deputy, and the state of the proceedings. -/
structure Attorney where
  /-- criminal proceedings are started ('pokrenut kazneni postupak') -/
  started : Bool
  indictmentConfirmed : Bool
  /-- the criminal proceedings have ended: the measure lasts only until then (added in the cross-check, MH-2337) -/
  proceedingsEnded : Bool
  /-- the convicting judgment is given, final or not -/
  convicted : Bool
  /-- the longest prison term prescribed for the offence, in years; 0 where a fine is the only main punishment -/
  maxPrisonYears : Nat
  /-- the dismissal procedure is started ('postupak smjenjivanja', čl. 25 and 27) -/
  dismissalProcedure : Bool
  detained : Bool
  /-- banned by the court from official duties (ZKP čl. 140a) -/
  restrictedByCourt : Bool
  deriving Repr

/-- What the Prime Minister, the mayor or the head of the municipality decides. -/
inductive Decision where
  | noRemoval
  /-- under čl. 26 st. 2, because of the criminal proceedings -/
  | becauseOfProceedings
  /-- under čl. 26 st. 2, because of the dismissal procedure -/
  | becauseOfDismissalProcedure
  deriving DecidableEq, Repr

def cantonalSource : Source :=
  { jurisdiction := .canton "Posavski", rank := .law, act := "Zakon o pravobraniteljstvu",
    gazette := "Narodne novine Županije Posavske 4/21, 11/25", article := "čl. 26 st. 2" }

def zkp (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o krivičnom postupku Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 35/03, 37/03 (ispr.), 56/03 (ispr.), 78/04, 28/05, 55/06, 27/07, 53/07, 9/09, 12/10, 8/13, 59/14, 74/20", article }

/-- čl. 26 st. 2 (quoted above). Conditions: criminal proceedings started and not ended (st. 5: 'do okončanja postupka'), or the dismissal procedure started. Compliant: the attorney is removed from the service on a ground that is given. -/
def remove : Norm Attorney Decision :=
  { source := cantonalSource
    scope := fun s => (s.started = true ∧ s.proceedingsEnded = false) ∨ s.dismissalProcedure = true
    deontic := .duty fun s d =>
      (d = .becauseOfProceedings ∧ s.started = true) ∨ (d = .becauseOfDismissalProcedure ∧ s.dismissalProcedure = true) }

/-- ZKP čl. 19: when consequences of the proceedings have begun. Up to five years or a fine: with the convicting judgment. Otherwise: with the
confirmation of the indictment. -/
def begun (s : Attorney) : Bool :=
  if s.maxPrisonYears ≤ 5 then s.convicted else s.indictmentConfirmed

/-- 'Ako ovim zakonom nije drugačije određeno'. -/
def otherwiseInZkp : Exception Attorney :=
  { source := zkp "čl. 140a st. 1 tač. a", holds := fun s => s.detained = true ∨ s.restrictedByCourt = true }

/-- ZKP čl. 19 (quoted above). Conditions: a limitation of rights is prescribed as a consequence of the proceedings (`isLimitation`, the reading of
the removal); its time has not come. Compliant: the attorney is not removed because of the criminal proceedings. -/
def notBefore (isLimitation : Prop) : Norm Attorney Decision :=
  { source := zkp "čl. 19"
    scope := fun s => isLimitation ∧ begun s = false
    exceptions := [otherwiseInZkp]
    deontic := .duty fun _ d => d ≠ .becauseOfProceedings }

def witness : Attorney :=
  { started := true, indictmentConfirmed := true, proceedingsEnded := false, convicted := false, maxPrisonYears := 1, dismissalProcedure := false, detained := false,
    restrictedByCourt := false }

theorem unsettled (r : Prop) : ¬ Settled remove (notBefore r) ∧ ¬ Settled (notBefore r) remove :=
  unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)

/-- The witness in words: the indictment of the cantonal attorney for a light bodily injury in private life (Krivični zakon FBiH čl. 173 st. 1, a fine or up to one year) is confirmed, so the proceedings are started on any
reading of 'pokrenut'. There is no detention, no ban by the court, no judgment and no dismissal procedure. The cantonal law orders the removal; under ZKP čl. 19 such a consequence begins only on the day of the convicting
judgment. -/
theorem conflict : GenuineConflict remove (notBefore True) :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl (Or.inl ⟨rfl, rfl⟩),
      ⟨⟨trivial, rfl⟩, fun e he => by
        cases List.mem_singleton.1 he
        exact fun hx => hx.elim Bool.false_ne_true Bool.false_ne_true⟩,
      fun _ ⟨hs, hn⟩ => hs.elim (fun h => hn h.1) fun h => Bool.false_ne_true h.2⟩,
    unsettled True⟩

/-! ## Controls -/

/-- The readings not taken: the removal limits no right because the pay is kept, or is a measure of the service outside čl. 19. -/
theorem no_conflict_if_no_limitation : ¬ GenuineConflict remove (notBefore False) :=
  fun ⟨_, h, _⟩ => h.2.1.1.1

/-- Where the dismissal procedure runs too, a removal because of it honours both. -/
theorem no_collision_with_dismissal_procedure (s : Attorney) (h : s.dismissalProcedure = true) : ¬ Collide remove (notBefore True) s :=
  fun ⟨_, _, hc⟩ => hc .becauseOfDismissalProcedure ⟨Or.inr ⟨rfl, h⟩, fun e => Decision.noConfusion e⟩

/-- Offences punishable by more than five years: once the indictment is confirmed the two laws agree. -/
theorem no_collision_heavier_confirmed (s : Attorney) (hy : 5 < s.maxPrisonYears) (hi : s.indictmentConfirmed = true) :
    ¬ Collide remove (notBefore True) s := by
  intro ⟨_, hb, _⟩
  have h := hb.1.2
  simp [begun, Nat.not_le.2 hy, hi] at h

/-- An attorney in detention: čl. 19 leaves the matter to the rules on detention. -/
theorem no_collision_in_detention (s : Attorney) (h : s.detained = true) : ¬ Collide remove (notBefore True) s :=
  fun ⟨_, hb, _⟩ => hb.2 otherwiseInZkp (List.mem_singleton.2 rfl) (Or.inl h)

/-- A heavier offence before the indictment is confirmed, on the reading that proceedings can be 'pokrenut' earlier: the removal then collides with the first
sentence of čl. 19 too. The witness of `conflict` does not need this reading. -/
theorem collision_heavier_before_indictment (s : Attorney) (hs : s.started = true) (he : s.proceedingsEnded = false) (hy : 5 < s.maxPrisonYears)
    (hi : s.indictmentConfirmed = false) (hd : s.detained = false) (hr : s.restrictedByCourt = false) (hp : s.dismissalProcedure = false) :
    Collide remove (notBefore True) s :=
  ⟨Norm.applies_of_no_exceptions rfl (Or.inl ⟨hs, he⟩),
    ⟨⟨trivial, by simp [begun, Nat.not_le.2 hy, hi]⟩, fun e he => by
      cases List.mem_singleton.1 he
      exact fun hx => hx.elim (fun h => Bool.false_ne_true (hd.symm.trans h)) (fun h => Bool.false_ne_true (hr.symm.trans h))⟩,
    fun _ ⟨h1, h2⟩ => h1.elim (fun h => h2 h.1) fun h => Bool.false_ne_true (hp.symm.trans h.2)⟩

end BihLaw.Findings.Bih2687
