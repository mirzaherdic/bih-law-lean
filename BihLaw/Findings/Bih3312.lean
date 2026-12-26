import BihLaw.Defeasible

/-!
# BIH-3312: Civil servant of the Federation charged with an offence in office punishable by up to five years: must be suspended at once when criminal proceedings start (FBiH Zakon o državnoj službi čl. 59 st. 1 tač. a) vs consequences of proceedings begin only with the convicting judgment (FBiH Zakon o krivičnom postupku čl. 19)

Formalized in MH-2335, on the model of BIH-2146 and 2675. The norms are shared with BIH-3313, 3314 and 3315. Civil service law: Zakon o državnoj službi u
Federaciji Bosne i Hercegovine (Službene novine Federacije BiH 29/03, 23/04, 39/04, 54/04, 67/05, 8/06, 4/12). Criminal procedure law: Zakon o krivičnom
postupku Federacije Bosne i Hercegovine ("ZKP", Službene novine Federacije BiH 35/03 to 74/20). Both are unofficial consolidations in `corpus/`.

* čl. 59 st. 1 ('Preventivna suspenzija'): 'Ako se pokrene postupak u skladu sa članom 58. ovo zakona, rukovodilac organa državne službe dužan je
  državnog službenika odmah suspendirati u slučajevima: a) protiv državnog službenika pokrene krivični postupak za krivično djelo počinjeno u vršenju
  službene dužnosti, i/ili; b) državni službenik nalazi u pritvoru.'
* čl. 58 st. 1: 'U slučaju da se protiv državnog službenika pokrene krivični postupak na osnovu istih činjenica koje su razmatrane u disciplinskom
  postupku, svi pokrenuti disciplinski postupci se suspendiraju.'
* čl. 59 st. 2: with the same opening, the head 'može suspendirati' where a) the offence may be punished by at least five years, b) the servant was
  caught in such an offence, 'i c) ako postoje ozbiljni razlozi koji ukazuju na izvršenje krivičnog djela'.
* čl. 59 st. 3 tač. a: the suspended servant 'prima puni iznos plaće'.
* čl. 1 st. 2, čl. 5: who is a civil servant.
* ZKP čl. 19 ('Posljedice pokretanja postupka'): 'Kad je propisano da pokretanje krivičnog postupka ima za posljedicu ograničenje određenih prava, ove
  posljedice, ako ovim zakonom nije drugačije određeno, nastupaju potvrđivanjem optužnice. Ako se radi o krivičnim djelima s propisanom kaznom zatvora
  do pet godina ili novčanom kaznom kao glavnom kaznom, ove posljedice nastupaju od dana kad je donesena osuđujuća presuda, bez obzira na to je li
  postala pravomoćna.'
* ZKP čl. 2 st. 2: before a final judgment the rights of the accused may be limited 'samo pod uvjetima koje propisuje ovaj zakon'.

**Is the suspension a 'posljedica pokretanja postupka'?** Yes, as decided for BIH-2146: it follows from the state of the proceedings alone. It takes away
the work, not the pay. On the reading **not** taken, a measure of the service outside čl. 19, nothing collides (`no_conflict_if_service_measure`).

**The power of čl. 59 st. 2.** Its opening is that of st. 1: it too exists only once criminal proceedings are started. A suspension under it is therefore
read as a consequence of the proceedings as well. The witness meets its grounds (a confirmed indictment means evidence of the offence; the maximum is five
years). On the other reading, st. 2 as a ground of its own, a suspension under it honours both laws (`no_collision_if_power_independent`), and only cases
without its grounds collide (`collision_without_power`).

**Priority.** One legal order, one rank. Two rules point opposite ways:

* *posterior* to the ZKP: the civil service law is in force since 1. 7. 2003 (published 30. 6. 2003, čl. 77: the day after; čl. 67 st. 1), the ZKP since
  1. 8. 2003 (čl. 459). No amendment of either law touched čl. 58, 59 or čl. 19;
* *specialis* to the civil service law. Čl. 19 states its condition in the words 'Kad je propisano da …': every case in which some provision attaches a
  limitation of rights to criminal proceedings. The times are what it orders ('nastupaju'), so they stand in the conduct. Čl. 59 is one such provision,
  for civil servants and offences in office.

That is a choice. If the times are put among the conditions of čl. 19 ('the time has not come'), the conditions cross, *specialis* points nowhere and the
later ZKP prevails (`settled_if_time_is_condition`). Čl. 76 st. 2 of the civil service law (contrary regulations are to be aligned with it) is an order to
those who made them, and no clause against a later law.
-/

namespace BihLaw.Findings.Bih3312

/-- A person and the state of criminal proceedings before the courts of the Federation (under the ZKP). -/
structure Person where
  /-- a civil servant to whom the law applies (čl. 1 st. 2), not excluded by čl. 5 -/
  civilServant : Bool
  /-- criminal proceedings are started -/
  started : Bool
  /-- on the facts considered in disciplinary proceedings (čl. 58 st. 1) -/
  sameFactsAsDisciplinary : Bool
  /-- the offence was committed in performing the official duty -/
  inOffice : Bool
  indictmentConfirmed : Bool
  /-- the convicting judgment is given, final or not -/
  convicted : Bool
  /-- the longest prison term prescribed for the offence, in years; 0 where a fine is the only main punishment -/
  maxPrisonYears : Nat
  /-- caught in committing the offence (čl. 59 st. 2 tač. b) -/
  caughtInAct : Bool
  /-- serious reasons point to the offence (čl. 59 st. 2 tač. c) -/
  seriousReasons : Bool
  /-- a provision other than čl. 59 attaches a limitation of rights to these proceedings -/
  otherLimitation : Bool
  detained : Bool
  /-- banned by the court from official duties (ZKP) -/
  restrictedByCourt : Bool
  deriving Repr

/-- What the head of the body decides. -/
inductive Decision where
  | noSuspension
  /-- under čl. 59 st. 1 -/
  | asOrdered
  /-- under the power of čl. 59 st. 2 -/
  | underPower
  deriving DecidableEq, Repr

/-- The conditions of čl. 59 st. 1 tač. a, with its opening words and čl. 58 st. 1. -/
def MustSuspend (s : Person) : Prop :=
  s.civilServant = true ∧ s.started = true ∧ s.sameFactsAsDisciplinary = true ∧ s.inOffice = true

/-- A ground of čl. 59 st. 2, its points read as separate cases ('u slučajevima'). -/
def powerGround (s : Person) : Bool :=
  (decide (5 ≤ s.maxPrisonYears)) || s.caughtInAct || s.seriousReasons

def fbihSource : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o državnoj službi u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 29/03, 23/04, 39/04, 54/04, 67/05, 8/06, 4/12", article := "čl. 59 st. 1 tač. a" }

def zkp (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o krivičnom postupku Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 35/03, 37/03 (ispr.), 56/03 (ispr.), 78/04, 28/05, 55/06, 27/07, 53/07, 9/09, 12/10, 8/13, 59/14, 74/20", article }

/-- čl. 59 st. 1 tač. a (quoted above), as binding through `source`; `binds` is whatever that needs beyond the article. Compliant: the servant is
suspended, as ordered or under the power of st. 2 where one of its grounds is given. -/
def suspendBy (source : Source) (enacted : Nat) (binds : Prop) : Norm Person Decision :=
  { source, enacted
    scope := fun s => binds ∧ MustSuspend s
    deontic := .duty fun s d => d = .asOrdered ∨ (d = .underPower ∧ powerGround s = true) }

/-- The federal law itself, in force on 1. 7. 2003. -/
def suspend : Norm Person Decision := suspendBy fbihSource 20030701 True

/-- ZKP čl. 19: the consequences of the proceedings have begun. Up to five years or a fine: with the convicting judgment. Otherwise: with the
confirmation of the indictment. -/
def begun (s : Person) : Bool :=
  if s.maxPrisonYears ≤ 5 then s.convicted else s.indictmentConfirmed

/-- 'Ako ovim zakonom nije drugačije određeno': detention, and the ban of čl. 140a. -/
def otherwiseInZkp : Exception Person :=
  { source := zkp "čl. 140a st. 1 tač. a", holds := fun s => s.detained = true ∨ s.restrictedByCourt = true }

/-- 'Kad je propisano da pokretanje krivičnog postupka ima za posljedicu ograničenje određenih prava': by čl. 59 (on the reading `isConsequence`) or by
another provision. -/
def LimitationPrescribed (isConsequence : Prop) (s : Person) : Prop :=
  (isConsequence ∧ MustSuspend s) ∨ s.otherLimitation = true

/-- Suspensions that are a consequence of the proceedings: the ordered one if `isConsequence`, the one under st. 2 unless it is a ground of its own. -/
def BecauseOfProceedings (isConsequence powerIndependent : Prop) (d : Decision) : Prop :=
  isConsequence ∧ (d = .asOrdered ∨ (d = .underPower ∧ ¬ powerIndependent))

/-- ZKP čl. 19 (quoted above), in force on 1. 8. 2003. Condition: a limitation of rights is prescribed as a consequence of the proceedings. Compliant: no
suspension because of the proceedings before its time. The readings are parameters. -/
def notBefore (isConsequence powerIndependent : Prop) : Norm Person Decision :=
  { source := zkp "čl. 19"
    enacted := 20030801
    scope := LimitationPrescribed isConsequence
    exceptions := [otherwiseInZkp]
    deontic := .duty fun s d => begun s = true ∨ ¬ BecauseOfProceedings isConsequence powerIndependent d }

/-! ## The collision, for every act that carries čl. 59 -/

theorem applies_zkp {p : Prop} {s : Person} (hs : MustSuspend s) (hd : s.detained = false) (hr : s.restrictedByCourt = false) :
    (notBefore True p).applies s :=
  ⟨Or.inl ⟨trivial, hs⟩, fun e he => by
    cases List.mem_singleton.1 he
    exact fun hx => hx.elim (fun h => Bool.false_ne_true (hd.symm.trans h)) (fun h => Bool.false_ne_true (hr.symm.trans h))⟩

/-- Every case of čl. 59 st. 1 tač. a in which the time of čl. 19 has not come and no court measure is in force. -/
theorem collision (src : Source) (e : Nat) (s : Person) (hs : MustSuspend s) (hb : begun s = false) (hd : s.detained = false)
    (hr : s.restrictedByCourt = false) : Collide (suspendBy src e True) (notBefore True False) s :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨trivial, hs⟩, applies_zkp hs hd hr, fun _ ⟨h1, h2⟩ =>
    h2.elim (fun h => Bool.false_ne_true (hb.symm.trans h)) fun h =>
      h ⟨trivial, h1.elim Or.inl fun x => Or.inr ⟨x.1, fun f => f⟩⟩⟩

/-- Where no ground of st. 2 is given, the laws collide whichever way st. 2 is read. -/
theorem collision_without_power (src : Source) (e : Nat) (p : Prop) (s : Person) (hs : MustSuspend s) (hb : begun s = false)
    (hd : s.detained = false) (hr : s.restrictedByCourt = false) (hg : powerGround s = false) :
    Collide (suspendBy src e True) (notBefore True p) s :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨trivial, hs⟩, applies_zkp hs hd hr, fun _ ⟨h1, h2⟩ =>
    h2.elim (fun h => Bool.false_ne_true (hb.symm.trans h)) fun h =>
      h1.elim (fun x => h ⟨trivial, Or.inl x⟩) fun x => Bool.false_ne_true (hg.symm.trans x.2)⟩

/-- The other reading of st. 2: with a ground of its own, a suspension under it honours both laws. -/
theorem no_collision_if_power_independent (src : Source) (e : Nat) (s : Person) (hg : powerGround s = true) :
    ¬ Collide (suspendBy src e True) (notBefore True True) s :=
  fun ⟨_, _, hc⟩ => hc .underPower ⟨Or.inr ⟨rfl, hg⟩, Or.inr fun ⟨_, h⟩ => h.elim (fun x => Decision.noConfusion x) fun x => x.2 trivial⟩

/-- The reading not taken: the suspension is a measure of the service and no consequence in the sense of čl. 19. -/
theorem no_conflict_if_service_measure (src : Source) (e : Nat) (b p : Prop) :
    ¬ GenuineConflict (suspendBy src e b) (notBefore False p) :=
  fun ⟨_, h, _⟩ => h.2.2 .asOrdered ⟨Or.inl rfl, Or.inr fun x => x.1⟩

/-- Offences punishable by more than five years: once the indictment is confirmed the two laws agree. -/
theorem no_collision_heavier_confirmed (src : Source) (e : Nat) (b p : Prop) (s : Person) (hy : 5 < s.maxPrisonYears)
    (hi : s.indictmentConfirmed = true) : ¬ Collide (suspendBy src e b) (notBefore True p) s :=
  fun ⟨_, _, hc⟩ => hc .asOrdered ⟨Or.inl rfl, Or.inl (by simp [begun, Nat.not_le.2 hy, hi])⟩

/-- A servant in detention: čl. 19 leaves the matter to the rules on detention. -/
theorem no_collision_in_detention (src : Source) (e : Nat) (b p : Prop) (s : Person) (h : s.detained = true) :
    ¬ Collide (suspendBy src e b) (notBefore True p) s :=
  fun ⟨_, hb, _⟩ => hb.2 otherwiseInZkp (List.mem_singleton.2 rfl) (Or.inl h)

def witness : Person :=
  { civilServant := true, started := true, sameFactsAsDisciplinary := true, inOffice := true, indictmentConfirmed := true, convicted := false,
    maxPrisonYears := 5, caughtInAct := false, seriousReasons := true, otherLimitation := false, detained := false, restrictedByCourt := false }

theorem witness_mustSuspend : MustSuspend witness := ⟨rfl, rfl, rfl, rfl⟩

/-! ## The federal law against the ZKP -/

/-- Someone who is no civil servant, to whose proceedings another provision attaches a limitation: under čl. 19, not under čl. 59. -/
def outsider : Person := { witness with civilServant := false, otherLimitation := true }

theorem specialis (p : Prop) : PrevailsBy .specialis suspend (notBefore True p) :=
  ⟨rfl, rfl, fun _ h => Or.inl ⟨trivial, h.2⟩, outsider, Or.inr rfl, fun h => Bool.false_ne_true h.2.1⟩

theorem posterior (p : Prop) : PrevailsBy .posterior (notBefore True p) suspend :=
  ⟨rfl, rfl,
    (by decide : "Zakon o krivičnom postupku Federacije Bosne i Hercegovine" ≠ "Zakon o državnoj službi u Federaciji Bosne i Hercegovine"),
    (by decide : 0 < 20030701), (by decide : 20030701 < 20030801)⟩

/-- An earlier special law against a later general one: neither is settled. -/
theorem unsettled (p : Prop) : ¬ Settled suspend (notBefore True p) ∧ ¬ Settled (notBefore True p) suspend :=
  unsettled_specialis_posterior (specialis p) (posterior p)

/-- The witness in words: the indictment of a civil servant of the Federation for negligent work in office (Krivični zakon FBiH čl. 387 st. 1, 'od tri
mjeseca do pet godina') is confirmed, on the facts of disciplinary proceedings already open. There is no detention, no ban by the court and no judgment.
Čl. 59 st. 1 tač. a orders the suspension at once; under ZKP čl. 19 such a consequence begins only on the day of the convicting judgment. -/
theorem conflict : GenuineConflict suspend (notBefore True False) :=
  ⟨witness, collision _ _ witness witness_mustSuspend rfl rfl rfl, unsettled False⟩

/-! ## The other placing of the times of čl. 19 -/

/-- Čl. 19 with its times among the conditions: it governs only cases in which the time has not come. -/
def notBeforeTimed : Norm Person Decision :=
  { notBefore True False with
    scope := fun s => LimitationPrescribed True s ∧ begun s = false
    deontic := .duty fun _ d => ¬ BecauseOfProceedings True False d }

/-- Then the conditions cross (after the convicting judgment only čl. 59 applies), *specialis* points nowhere and the later ZKP prevails: the pair would
be settled and no finding. -/
theorem settled_if_time_is_condition : Settled notBeforeTimed suspend := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by decide, by decide, by decide⟩, ?_⟩
  intro β hp
  cases β with
  | specialis =>
    exact absurd (hp.2.2.1 { witness with convicted := true } ⟨trivial, rfl, rfl, rfl, rfl⟩).2 (by decide)
  | posterior => exact absurd hp.2.2.2.2 (by decide)
  | superior =>
    rcases hp.1 with h | h | h
    · exact absurd h.2 (by decide)
    · exact Jurisdiction.noConfusion h.1
    · exact h
  | express => exact hp.elim (fun h => h) fun h => h.1

end BihLaw.Findings.Bih3312
