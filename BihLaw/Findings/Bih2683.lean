import BihLaw.Defeasible

/-!
# BIH-2683: the police commissioner of Zeničko-dobojski kanton charged with an offence punishable by up to five years: mandatory suspension (Zakon o unutrašnjim poslovima čl. 53 st. 1) vs consequences of proceedings only from the convicting judgment (FBiH Zakon o krivičnom postupku čl. 19)

Formalized in MH-1950 on the model of BIH-2146. Cantonal act: Zakon o unutrašnjim poslovima Zeničko-dobojskog kantona (Službene novine Zeničko-dobojskog kantona 13/18, 6/19, 22/19, 21/20, 10/21, 8/23).
Federal act: Zakon o krivičnom postupku Federacije Bosne i Hercegovine ("ZKP", Službene novine Federacije BiH 35/03 to 74/20), an unofficial consolidation in `corpus/`.

* čl. 53 st. 1: 'Policijski komesar se privremeno suspenduje sa rada ako je protiv njega potvrđena optužnica za krivično djelo do okončanja krivičnog postupka.'
* čl. 53 st. 2: 'Vlada Kantona na prijedlog ministra donosi odluku o privremenoj suspenziji u skladu sa stavom (1) ovog člana i odluka o suspenziji je konačna.'
* čl. 53 st. 3 and 4: the weapon, the badge and the official card are taken away, the uniform is forbidden, 85 % of the pay is left.
* ZKP čl. 19 ('Posljedice pokretanja postupka'): 'Kad je propisano da pokretanje krivičnog postupka ima za posljedicu ograničenje određenih
  prava, ove posljedice, ako ovim zakonom nije drugačije određeno, nastupaju potvrđivanjem optužnice. Ako se radi o krivičnim djelima s
  propisanom kaznom zatvora do pet godina ili novčanom kaznom kao glavnom kaznom, ove posljedice nastupaju od dana kad je donesena osuđujuća
  presuda, bez obzira na to je li postala pravomoćna.'
* ZKP čl. 2 st. 2: 'Prije donošenja pravomoćne presude osumnjičeni, odnosno optuženi može biti ograničen u svojoj slobodi i drugim pravima, samo
  pod uvjetima koje propisuje ovaj zakon.'

**A duty.** St. 1 orders the suspension ('se … suspenduje') for every offence. St. 2 says who decides and in which form, 'u skladu sa stavom (1)'; it leaves the Government no choice.

**Is the suspension a 'posljedica pokretanja postupka'?** Yes, as decided for BIH-2146 to 2148: it follows from the state of the proceedings alone, without an assessment of the service's
interest, lasts until they end and takes away the work, the weapon and badge and part of the pay. The provision names the confirmed indictment and not 'pokretanje', as in BIH-2147 and 2148. On the reading **not** taken, a
measure of the service outside čl. 19, nothing collides (`no_conflict_if_service_measure`).

**Other grounds.** Čl. 53 has none, nor do the rules on the commissioner's disciplinary liability (čl. 45 to 51). The Zakon o policijskim službenicima of the canton lets a police officer be suspended for disciplinary
proceedings, or on suspicion with regard to the nature of the offence or breach (čl. 114 st. 1 and 2), but by decision of the commissioner (st. 3), so it is not made for the commissioner. Should it be applied all the same, a suspension on such a
ground meets the cantonal duty here (`otherGround`) and nothing collides (`no_collision_with_other_ground`). The witness has no such ground: the offence is a light injury outside the service.

**'Ako ovim zakonom nije drugačije određeno'**: detention and the court's ban on official duties (ZKP čl. 140a st. 1 tač. a) are written as an exception of čl. 19.

**Priority.** Two legal orders and no clause of either act on the other: neither the later nor the more special law settles the pair.
-/

namespace BihLaw.Findings.Bih2683

/-- The commissioner and the state of the criminal proceedings. -/
structure Commissioner where
  indictmentConfirmed : Bool
  /-- the criminal proceedings have ended: the measure lasts only until then (added in the cross-check, MH-2337) -/
  proceedingsEnded : Bool
  /-- the convicting judgment is given, final or not -/
  convicted : Bool
  /-- the longest prison term prescribed for the offence, in years; 0 where a fine is the only main punishment -/
  maxPrisonYears : Nat
  detained : Bool
  /-- banned by the court from official duties (ZKP čl. 140a) -/
  restrictedByCourt : Bool
  /-- a ground of suspension that does not lie in the criminal proceedings is given -/
  otherGround : Bool
  deriving Repr

/-- What the Government of the canton decides. -/
inductive Decision where
  | noSuspension
  /-- under čl. 53 st. 1, because of the proceedings -/
  | becauseOfProceedings
  | onOtherGround
  deriving DecidableEq, Repr

def cantonalSource : Source :=
  { jurisdiction := .canton "Zeničko-dobojski", rank := .law, act := "Zakon o unutrašnjim poslovima Zeničko-dobojskog kantona",
    gazette := "Službene novine Zeničko-dobojskog kantona 13/18, 6/19, 22/19, 21/20, 10/21, 8/23", article := "čl. 53 st. 1" }

def zkp (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o krivičnom postupku Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 35/03, 37/03 (ispr.), 56/03 (ispr.), 78/04, 28/05, 55/06, 27/07, 53/07, 9/09, 12/10, 8/13, 59/14, 74/20", article }

/-- čl. 53 st. 1 with st. 2 (quoted above). Conditions: the indictment is confirmed, whatever the offence, and the proceedings have not ended. Compliant: the commissioner is suspended, because of the proceedings or on another ground
that is given. -/
def suspend : Norm Commissioner Decision :=
  { source := cantonalSource
    scope := fun s => s.indictmentConfirmed = true ∧ s.proceedingsEnded = false
    deontic := .duty fun s d => d = .becauseOfProceedings ∨ (d = .onOtherGround ∧ s.otherGround = true) }

/-- ZKP čl. 19: when consequences of the proceedings have begun. Up to five years or a fine: with the convicting judgment. Otherwise: with the
confirmation of the indictment. -/
def begun (s : Commissioner) : Bool :=
  if s.maxPrisonYears ≤ 5 then s.convicted else s.indictmentConfirmed

/-- 'Ako ovim zakonom nije drugačije određeno'. -/
def otherwiseInZkp : Exception Commissioner :=
  { source := zkp "čl. 140a st. 1 tač. a", holds := fun s => s.detained = true ∨ s.restrictedByCourt = true }

/-- ZKP čl. 19 (quoted above). Conditions: a limitation of rights is prescribed as a consequence of the proceedings (`isConsequence`, the reading of
the suspension); its time has not come. Compliant: the commissioner is not suspended because of the proceedings. -/
def notBefore (isConsequence : Prop) : Norm Commissioner Decision :=
  { source := zkp "čl. 19"
    scope := fun s => isConsequence ∧ begun s = false
    exceptions := [otherwiseInZkp]
    deontic := .duty fun _ d => d ≠ .becauseOfProceedings }

def witness : Commissioner :=
  { indictmentConfirmed := true, proceedingsEnded := false, convicted := false, maxPrisonYears := 1, detained := false, restrictedByCourt := false, otherGround := false }

theorem unsettled (r : Prop) : ¬ Settled suspend (notBefore r) ∧ ¬ Settled (notBefore r) suspend :=
  unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)

/-- The witness in words: the indictment of the commissioner for a light bodily injury in private life (Krivični zakon FBiH čl. 173 st. 1, a fine or up to one year) is confirmed. There is
no detention, no ban by the court, no judgment and no other ground of suspension. The cantonal law orders the suspension; under ZKP čl. 19 such a consequence begins only on the day of the convicting judgment. -/
theorem conflict : GenuineConflict suspend (notBefore True) :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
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
theorem no_collision_with_other_ground (s : Commissioner) (h : s.otherGround = true) : ¬ Collide suspend (notBefore True) s :=
  fun ⟨_, _, hc⟩ => hc .onOtherGround ⟨Or.inr ⟨rfl, h⟩, fun e => Decision.noConfusion e⟩

/-- Offences punishable by more than five years never collide: the canton waits for the confirmed indictment, and from then on čl. 19 lets the consequence begin. -/
theorem no_collision_heavier (s : Commissioner) (hy : 5 < s.maxPrisonYears) : ¬ Collide suspend (notBefore True) s := by
  intro ⟨ha, hb, _⟩
  have hi : s.indictmentConfirmed = true := ha.1.1
  have h := hb.1.2
  simp [begun, Nat.not_le.2 hy, hi] at h

/-- A commissioner in detention: čl. 19 leaves the matter to the rules on detention. -/
theorem no_collision_in_detention (s : Commissioner) (h : s.detained = true) : ¬ Collide suspend (notBefore True) s :=
  fun ⟨_, hb, _⟩ => hb.2 otherwiseInZkp (List.mem_singleton.2 rfl) (Or.inl h)

end BihLaw.Findings.Bih2683
