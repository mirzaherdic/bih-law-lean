import BihLaw.Defeasible

/-!
# BIH-2680: an employee, office holder or contractor of a higher education institution in Tuzlanski kanton charged with a listed offence punishable by up to five years: mandatory suspension or end of the contract (Zakon o visokom obrazovanju čl. 59 st. 3, 7, 10) vs consequences of proceedings only from the convicting judgment (FBiH Zakon o krivičnom postupku čl. 19)

Formalized in MH-1950 on the model of BIH-2146. This module also holds what BIH-2690 (the same article in Bosansko-podrinjski kanton) shares: the person, the measure and
both norms. Cantonal act: Zakon o visokom obrazovanju (Službene novine Tuzlanskog kantona 21/21 – prečišćeni tekst, 22/21 – autentično tumačenje, 5/22, 11/22, 16/22, 5/25, 14/25).
Federal act: Zakon o krivičnom postupku Federacije Bosne i Hercegovine ("ZKP", Službene novine Federacije BiH 35/03 to 74/20), an unofficial consolidation in `corpus/`.

* čl. 59 st. 3: 'U slučaju kada je protiv zaposlenika visokoškolske ustanove potvrđena optužnica za krivična djela podmićivanja i protiv službene i druge odgovorne dužnosti,
  … krivotvorenje isprave, posebni slučajevi krivotvorenja isprave ili za druga krivična djela za koja se može izreći kazna zatvora veća od pet godina rektor univerziteta,
  odnosno direktor visoke škole kao visokoškolske ustanove obavezan je donijeti odluku o suspenziji tog zaposlenika do okončanja krivičnog postupka.'
* čl. 59 st. 7: 'Odredba stava (3) ovog člana shodno se primjenjuje i na nosioce funkcija u visokoškolskoj ustanovi, u kojem slučaju organ nadležan za njegovo imenovanje i
  razrješenje donosi odluku o suspenziji (najduže do isteka mandata)'.
* čl. 59 st. 10: 'U slučaju iz stavova (2), (3) i (4) ovog člana, sa licima koja na visokoškolskoj ustanovi nisu u radnom odnosu, ali su angažovana po osnovu nekog drugog
  ugovora, visokoškolska ustanova je obavezna po saznanju postojanja takvog slučaja, bez odlaganja, ugovor jednostrano raskinuti.'
* čl. 59 st. 8: during the suspension 50 % of the basic pay is left.
* ZKP čl. 19 ('Posljedice pokretanja postupka'): 'Kad je propisano da pokretanje krivičnog postupka ima za posljedicu ograničenje određenih
  prava, ove posljedice, ako ovim zakonom nije drugačije određeno, nastupaju potvrđivanjem optužnice. Ako se radi o krivičnim djelima s
  propisanom kaznom zatvora do pet godina ili novčanom kaznom kao glavnom kaznom, ove posljedice nastupaju od dana kad je donesena osuđujuća
  presuda, bez obzira na to je li postala pravomoćna.'
* ZKP čl. 2 st. 2: 'Prije donošenja pravomoćne presude osumnjičeni, odnosno optuženi može biti ograničen u svojoj slobodi i drugim pravima, samo
  pod uvjetima koje propisuje ovaj zakon.'

**The list and the threshold.** 'Ili za druga krivična djela za koja se može izreći kazna zatvora veća od pet godina' adds other offences to the named ones; it does not limit
those. Forging a document, a named offence, never carries more than five years (Krivični zakon FBiH čl. 373 st. 1: a fine or up to three years; st. 2: three months to five years; čl. 374
refers to st. 1), so on the narrower reading its name would say nothing. That reading is proved as a control (`no_collision_if_only_heavier`).

**Is the measure a 'posljedica pokretanja postupka'?** Yes, as decided for BIH-2146 to 2148. The suspension follows from the state of the proceedings alone, nobody weighs the interest
of the institution, it lasts until the proceedings end and takes away the work and half of the basic pay. The provision names the confirmed indictment and not 'pokretanje', as in BIH-2147 and
2148. The end of a contract under st. 10 has the same cause and goes further: the right is lost and not suspended, and no paragraph gives it back after an acquittal (st. 9 speaks of
employees and office holders only). On the reading **not** taken, a measure of the employer outside čl. 19, nothing collides (`no_conflict_if_employer_measure`).

**'Donosi odluku' (st. 7)** is a duty: the paragraph applies st. 3 ('obavezan je donijeti') and only changes who decides.

**Other grounds.** Čl. 59 knows no other ground of suspension than detention (st. 2, left to the ZKP). Should another rule or the contract itself give a ground that does not lie
in the proceedings, a measure on it is counted as meeting the cantonal duty (`otherGround`), in favour of no conflict (`no_collision_with_other_ground`). The witnesses have none.

**'Ako ovim zakonom nije drugačije određeno'**: detention and the court's ban on business activities or official duties (ZKP čl. 140a st. 1 tač. a) are written as an exception of čl. 19.

**Priority.** Two legal orders and no clause of either act on the other: neither the later nor the more special law settles the pair.
-/

namespace BihLaw.Findings.Bih2680

/-- The capacity in which čl. 59 reaches the person. One who is an employee and holds an office is a case of both paragraphs, one after the other. -/
inductive Capacity where
  /-- 'zaposlenik visokoškolske ustanove' (st. 3) -/
  | employee
  /-- 'nosilac funkcije u visokoškolskoj ustanovi', the mandate running (st. 7) -/
  | officeHolder
  /-- not employed, engaged 'po osnovu nekog drugog ugovora' (st. 10) -/
  | contractor
  deriving DecidableEq, Repr

/-- A person at a higher education institution of the canton and the state of the criminal proceedings. -/
structure Person where
  capacity : Capacity
  indictmentConfirmed : Bool
  /-- the offence is one of those st. 3 names, alone or by group -/
  namedOffence : Bool
  /-- the longest prison term prescribed for the offence, in years; 0 where a fine is the only main punishment -/
  maxPrisonYears : Nat
  /-- the criminal proceedings have ended: the measure lasts only until then (added in the cross-check, MH-2337) -/
  proceedingsEnded : Bool
  /-- the convicting judgment is given, final or not -/
  convicted : Bool
  /-- the institution has learned of the indictment (st. 10: 'po saznanju') -/
  institutionKnows : Bool
  detained : Bool
  /-- banned by the court from business activities or official duties (ZKP čl. 140a) -/
  restrictedByCourt : Bool
  /-- a ground for the measure that does not lie in the proceedings is given by another rule or the contract -/
  otherGround : Bool
  deriving Repr

/-- What the rector, the director, the appointing body or the institution decides. The measure is the suspension (st. 3, 7) or the end of the contract (st. 10). -/
inductive Decision where
  | noMeasure
  /-- because of the proceedings -/
  | becauseOfProceedings
  | onOtherGround
  deriving DecidableEq, Repr

def tk (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law, act := "Zakon o visokom obrazovanju",
    gazette := "Službene novine Tuzlanskog kantona 21/21 – prečišćeni tekst, 22/21 – autentično tumačenje, 5/22, 11/22, 16/22, 5/25, 14/25", article }

def zkp (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o krivičnom postupku Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 35/03, 37/03 (ispr.), 56/03 (ispr.), 78/04, 28/05, 55/06, 27/07, 53/07, 9/09, 12/10, 8/13, 59/14, 74/20", article }

/-- The case of st. 3: the indictment is confirmed and the proceedings have not ended ('do okončanja krivičnog postupka'), for a named offence or for another one punishable by more than five years. -/
def Charged (s : Person) : Prop :=
  s.indictmentConfirmed = true ∧ s.proceedingsEnded = false ∧ (s.namedOffence = true ∨ 5 < s.maxPrisonYears)

/-- The measure is taken, because of the proceedings or on another ground that is given. -/
def Taken (s : Person) (d : Decision) : Prop :=
  d = .becauseOfProceedings ∨ (d = .onOtherGround ∧ s.otherGround = true)

/-- čl. 59 st. 3 (quoted above). Conditions: an employee; the case `Charged`. Compliant: the employee is suspended. -/
def suspendEmployee (src : Source) : Norm Person Decision :=
  { source := src
    scope := fun s => s.capacity = .employee ∧ Charged s
    deontic := .duty Taken }

/-- čl. 59 st. 7 (quoted above). Conditions: an office holder whose mandate is running; the case `Charged` ('odredba stava (3) … shodno se primjenjuje'). Compliant: the office
holder is suspended. -/
def suspendOfficeHolder (src : Source) : Norm Person Decision :=
  { source := src
    scope := fun s => s.capacity = .officeHolder ∧ Charged s
    deontic := .duty Taken }

/-- čl. 59 st. 10 (quoted above) in the case of st. 3. Conditions: a person engaged under another contract; the case `Charged`; the institution knows of it. Compliant: the
contract is ended. (The cases of st. 2 and 4, detention and a sentence, are left out: čl. 19 does not reach them.) -/
def endContract (src : Source) : Norm Person Decision :=
  { source := src
    scope := fun s => s.capacity = .contractor ∧ Charged s ∧ s.institutionKnows = true
    deontic := .duty Taken }

/-- ZKP čl. 19: when consequences of the proceedings have begun. Up to five years or a fine: with the convicting judgment. Otherwise: with the
confirmation of the indictment. -/
def begun (s : Person) : Bool :=
  if s.maxPrisonYears ≤ 5 then s.convicted else s.indictmentConfirmed

/-- 'Ako ovim zakonom nije drugačije određeno'. -/
def otherwiseInZkp : Exception Person :=
  { source := zkp "čl. 140a st. 1 tač. a", holds := fun s => s.detained = true ∨ s.restrictedByCourt = true }

/-- ZKP čl. 19 (quoted above). Conditions: a limitation of rights is prescribed as a consequence of the proceedings (`isConsequence`, the reading of
the measure); its time has not come. Compliant: the measure is not taken because of the proceedings. -/
def notBefore (isConsequence : Prop) : Norm Person Decision :=
  { source := zkp "čl. 19"
    scope := fun s => isConsequence ∧ begun s = false
    exceptions := [otherwiseInZkp]
    deontic := .duty fun _ d => d ≠ .becauseOfProceedings }

/-- Čl. 19 governs a person not yet convicted of an offence punishable by up to five years, outside detention and court bans. -/
theorem notBefore_applies {s : Person} (hy : s.maxPrisonYears ≤ 5) (hc : s.convicted = false) (hd : s.detained = false)
    (hr : s.restrictedByCourt = false) : (notBefore True).applies s :=
  ⟨⟨trivial, by simp [begun, hy, hc]⟩, fun e he => by
    cases List.mem_singleton.1 he
    exact fun hx => hx.elim (fun h => Bool.false_ne_true (hd.symm.trans h)) (fun h => Bool.false_ne_true (hr.symm.trans h))⟩

/-- Without another ground no decision both takes the measure and does not take it because of the proceedings. -/
theorem no_decision {s : Person} (ho : s.otherGround = false) (d : Decision) : ¬ (Taken s d ∧ d ≠ .becauseOfProceedings) :=
  fun ⟨h1, h2⟩ => h1.elim h2 fun h => Bool.false_ne_true (ho.symm.trans h.2)

/-- A person with the indictment confirmed for forging a document (Krivični zakon FBiH čl. 373 st. 1, a fine or up to three years), a named offence. -/
def charged (c : Capacity) : Person :=
  { capacity := c, indictmentConfirmed := true, proceedingsEnded := false, namedOffence := true, maxPrisonYears := 3, convicted := false, institutionKnows := true,
    detained := false, restrictedByCourt := false, otherGround := false }

theorem unsettled_tk (n : Norm Person Decision) (a : String) (hs : n.source = tk a) (hy : ∀ x, ¬ n.yields x) (r : Prop) :
    ¬ Settled n (notBefore r) ∧ ¬ Settled (notBefore r) n :=
  unsettled_of_order_ne (by rw [hs]; exact fun h => Jurisdiction.noConfusion h) (hy _) (fun h => h)

/-- The witness in words: the indictment of a lecturer for forging a document is confirmed. The offence carries a fine or up to three years. There is no detention, no ban by the
court, no judgment and no other ground for a suspension. St. 3 names the offence and obliges the rector to suspend; under ZKP čl. 19 such a consequence begins only on the day of the
convicting judgment. -/
theorem conflict : GenuineConflict (suspendEmployee (tk "čl. 59 st. 3")) (notBefore True) :=
  ⟨charged .employee,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, Or.inl rfl⟩, notBefore_applies (by decide) rfl rfl rfl, no_decision rfl⟩,
    unsettled_tk _ _ rfl (fun _ h => h) True⟩

/-- The same for an office holder, a dean for example, whom the appointing body must suspend (st. 7). -/
theorem conflict_office_holder : GenuineConflict (suspendOfficeHolder (tk "čl. 59 st. 7")) (notBefore True) :=
  ⟨charged .officeHolder,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, Or.inl rfl⟩, notBefore_applies (by decide) rfl rfl rfl, no_decision rfl⟩,
    unsettled_tk _ _ rfl (fun _ h => h) True⟩

/-- The same for a person who teaches under a contract for services: the institution, once it knows, must end the contract (st. 10). -/
theorem conflict_contractor : GenuineConflict (endContract (tk "čl. 59 st. 10")) (notBefore True) :=
  ⟨charged .contractor,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, ⟨rfl, rfl, Or.inl rfl⟩, rfl⟩, notBefore_applies (by decide) rfl rfl rfl, no_decision rfl⟩,
    unsettled_tk _ _ rfl (fun _ h => h) True⟩

/-! ## Controls (for each cantonal norm `n`) -/

/-- The reading not taken: the measure is one of the employer and no consequence in the sense of čl. 19. -/
theorem no_conflict_if_employer_measure (n : Norm Person Decision) : ¬ GenuineConflict n (notBefore False) :=
  fun ⟨_, h, _⟩ => h.2.1.1.1

/-- Where another ground is given, a measure on it honours both. -/
theorem no_collision_with_other_ground (src : Source) (s : Person) (h : s.otherGround = true) :
    ¬ Collide (suspendEmployee src) (notBefore True) s ∧ ¬ Collide (suspendOfficeHolder src) (notBefore True) s ∧
      ¬ Collide (endContract src) (notBefore True) s :=
  ⟨fun ⟨_, _, hc⟩ => hc .onOtherGround ⟨Or.inr ⟨rfl, h⟩, fun e => Decision.noConfusion e⟩,
   fun ⟨_, _, hc⟩ => hc .onOtherGround ⟨Or.inr ⟨rfl, h⟩, fun e => Decision.noConfusion e⟩,
   fun ⟨_, _, hc⟩ => hc .onOtherGround ⟨Or.inr ⟨rfl, h⟩, fun e => Decision.noConfusion e⟩⟩

/-- Offences punishable by more than five years: once the indictment is confirmed čl. 19 lets the consequence begin. The narrower reading of the list, by which st. 3 means
only such offences, therefore leaves no collision. -/
theorem no_collision_if_only_heavier (n : Norm Person Decision) (s : Person) (hy : 5 < s.maxPrisonYears) (hi : s.indictmentConfirmed = true) :
    ¬ Collide n (notBefore True) s := by
  intro ⟨_, hb, _⟩
  have h := hb.1.2
  simp [begun, Nat.not_le.2 hy, hi] at h

/-- A person in detention: čl. 19 leaves the matter to the rules on detention. -/
theorem no_collision_in_detention (n : Norm Person Decision) (s : Person) (h : s.detained = true) : ¬ Collide n (notBefore True) s :=
  fun ⟨_, hb, _⟩ => hb.2 otherwiseInZkp (List.mem_singleton.2 rfl) (Or.inl h)

end BihLaw.Findings.Bih2680
