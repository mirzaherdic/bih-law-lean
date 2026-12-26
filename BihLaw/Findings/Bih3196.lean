import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Patterns.Numeric
import BihLaw.Findings.Bih2396

/-!
# BIH-3196: fine for a legal person that obstructs the Indirect Taxation Authority: 2 % of turnover, up to 500.000 KM (state Zakon o postupku indirektnog oporezivanja čl. 121 st. 4) vs at most 200.000 KM (state Zakon o prekršajima čl. 19 st. 3)

Formalized in MH-2201. This module also holds what BIH-3197 to BIH-3201 share: the situation type, the limits of čl. 19 as they meet tax
fines, and the general theorems.

**The law on misdemeanours** ("ZP"): Zakon o prekršajima, Službeni glasnik BiH 41/07, 18/12, 36/14, 81/15, 65/20.
* čl. 19 st. 2: '… a pravnom licu u najmanjem iznosu od 500,00 KM.' (since 36/14, in force 20. 5. 2014).
* čl. 19 st. 3: 'Zakonom se može propisati fizičkom licu novčana kazna u najvećem iznosu od 10.000,00 KM, odgovornom licu u pravnom licu novčana
  kazna u najvećem iznosu od 20.000,00 KM, a pravnom licu novčana kazna u najvećem iznosu od 200.000,00 KM.'
* čl. 19 st. 5: 'Za prekršaj, koji počini pojedinac obavljajući samostalnu poslovnu djelatnost, zakonom se može propisati novčana kazna u najvećem
  iznosu od 20.000,00 KM, …'
* čl. 19 st. 6: 'Za prekršaj iz oblasti poreza i carina, novčane kazne mogu se propisati u višestrukom iznosu poreske ili carinske obaveze koja je
  trebalo da bude plaćena, ili kao procenat ili višestruki iznos vrijednosti robe koja je predmet prekršaja, ali ne u iznosu većem od 200.000,00 KM.'
  St. 3, 5 and 6 are as in 41/07 (in force 12. 6. 2007).

That these limits reach the power to fine under an older law, although worded 'može se propisati', is an inference decided in MH-1810; its grounds are in
`BihLaw.Findings.Bih2396`. The other reading is the control `no_conflict_if_legislator_only`.

**The indirect tax procedure law** ("ZPIO"): Zakon o postupku indirektnog oporezivanja, Službeni glasnik BiH 89/05, 100/13 (89/05 published
23. 12. 2005, in force on the eighth day, čl. 149; 100/13 changed čl. 10, 11 and 52 only).
* čl. 121 st. 1: 'Teški prekršaj indirektnih poreza je otpor, opstrukcija ili neopravdani izgovor ili odbijanje poštovanja radnji UIO.'
* čl. 121 st. 4: 'Kazna za prekršaj iz stava (1) ovog člana iznosi 2% od prethodnog godišnjeg prometa prekršioca s minimumom od 10.000 KM i
  maksimumom od 500.000 KM.'
* čl. 104 st. 2 and 3: acts that are no misdemeanour (force majeure, …), and no liability after a voluntary correction.
* čl. 2 st. 2: 'U slučaju da su odredbe drugih zakona u suprotnosti s odredbama ovog zakona, primjenjuju se odredbe ovog zakona.'

Modelling choices.
* Conduct: the amount of the fine, in fening. Bases (turnover, tax) are whole KM, so every percentage used is exact.
* **St. 6 against st. 3 and 5.** St. 6 is the special rule for fines measured by the tax or customs duty due or by the value of the goods. Turnover is
  neither, so čl. 121 st. 4 stays under st. 3 and 5. If st. 6 took every tax fine, its own ceiling is the same 200.000 KM (`conflict_if_st6_for_all_tax_fines`).

**Priority.** One legal order, one rank. ZPIO is earlier and narrower and has the clause of čl. 2 st. 2 (taken here at full strength, `overrides`); ZP is
later and general and has no clause. *Specialis* and the clause point to ZPIO, *posterior* to ZP: unsettled.
-/

namespace BihLaw.Findings.Bih3196

open BihLaw BihLaw.Patterns

abbrev Fine := Qty .fening
abbrev Offender := BihLaw.Findings.Bih2396.Offender

/-- The provision that lays the misdemeanour down. -/
inductive Provision where
  /-- ZPIO čl. 121 st. 1: obstruction. -/
  | obstruction
  /-- ZPIO čl. 115 st. 1: indirect tax not paid in time. -/
  | unpaidTax
  /-- Zakon o PDV čl. 67 st. 1 tač. 1: VAT charged on the transfer of a business. -/
  | vatOnTransfer
  /-- Zakon o PDV čl. 67 st. 1 tač. 2: VAT not charged and not paid on the base. -/
  | vatNotCharged
  /-- Zakon o PDV čl. 67 st. 1 tač. 11: no invoice, or no copy kept. -/
  | vatInvoice
  /-- Zakon o PDV čl. 67 st. 1 tač. 13: books not kept. -/
  | vatBooks
  /-- The excise return of Zakon o akcizama čl. 27 not filed in time (ZA čl. 41 st. 2; ZPIO čl. 120). -/
  | exciseReturn
  /-- The return or document of another indirect tax not filed in time (ZPIO čl. 120). -/
  | otherReturn
  /-- Another tax or customs provision whose fine is measured by the duty due or by the value of the goods. -/
  | otherTaxMeasured
  /-- Another law of BiH, outside taxes and customs. -/
  | otherLaw
  /-- A decision of the Council of Ministers ('drugi propis', ZP čl. 4). -/
  | otherRegulation
  deriving Repr, DecidableEq

/-- 'prekršaj iz oblasti poreza i carina' (ZP čl. 19 st. 6). -/
def Provision.isTax : Provision → Bool
  | .otherLaw => false
  | .otherRegulation => false
  | _ => true

/-- The fine is measured by the tax or customs duty due, or by the value of the goods (ZP čl. 19 st. 6). -/
def Provision.dutyMeasured : Provision → Bool
  | .unpaidTax => true
  | .vatOnTransfer => true
  | .vatNotCharged => true
  | .otherTaxMeasured => true
  | _ => false

/-- An offender fined for a misdemeanour of a regulation of BiH, without mitigating circumstances. Amounts are in whole KM. -/
structure Case where
  offender : Offender
  provision : Provision
  /-- 'prethodni godišnji promet prekršioca' (ZPIO čl. 121 st. 4). -/
  turnover : Nat := 0
  /-- The unpaid or uncharged tax, or the VAT charged without ground: the base of the percentage. -/
  tax : Nat := 0
  /-- One of the grounds of ZPIO čl. 115 st. 3 tač. c: concealment, false means, irregular books above 10 %. -/
  gravest : Bool := false
  /-- The conditions of ZPIO čl. 112 are met: full cooperation, no appeal, payment in time. -/
  halved : Bool := false
  /-- A ground of ZPIO čl. 104 st. 2 or 3: no misdemeanour, or no liability after a voluntary correction. -/
  excused : Bool := false
  /-- A ground of Zakon o PDV čl. 67 st. 4: a repeated offence, obstruction of discovery, deceit. -/
  aggravated : Bool := false
  /-- The greatest fine ZPIO lays down for the same act, in KM; 0 where it lays down none. -/
  zpioFine : Nat := 0
  /-- 'ekonomska šteta za UIO ili ekonomski rizik javnim prihodima' (ZPIO čl. 120 st. 3). -/
  damage : Bool := false
  deriving Repr

/-! ## The limits of ZP čl. 19 -/

def zpSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o prekršajima",
    gazette := "Službeni glasnik BiH 41/07, 18/12, 36/14, 81/15, 65/20", article := article }

/-- St. 6 takes the fines it measures out of st. 3 and 5. -/
def dutyMeasuredException : Exception Case :=
  { source := zpSource "čl. 19 st. 6", holds := fun c => c.provision.dutyMeasured = true }

/-- St. 5 takes the individual carrying on an independent business out of st. 3. -/
def traderException : Exception Case :=
  { source := zpSource "čl. 19 st. 5", holds := fun c => c.offender = .trader }

/-- ZP čl. 19 st. 2 (quoted above): the least fine of each class of offender. No other condition. Dated by 36/14, which wrote its figures. -/
def floor : Norm Case Fine :=
  { source := zpSource "čl. 19 st. 2"
    enacted := 20140520
    scope := fun _ => True
    deontic := .duty fun c f => km (Bih2396.least c.offender) ≤ f }

/-- ZP čl. 19 st. 3 (quoted above). Condition: the fine is laid down by a law ('zakonom'). Exceptions: st. 5 and st. 6. -/
def ceiling : Norm Case Fine :=
  { source := zpSource "čl. 19 st. 3"
    enacted := 20070612
    scope := fun c => c.provision ≠ .otherRegulation
    exceptions := [traderException, dutyMeasuredException]
    deontic := .duty fun c f => f ≤ km (Bih2396.greatest c.offender) }

/-- ZP čl. 19 st. 5, first half (quoted above). Conditions: an individual carrying on an independent business; a fine laid down by a law.
Exception: st. 6. -/
def traderCeiling : Norm Case Fine :=
  { source := zpSource "čl. 19 st. 5"
    enacted := 20070612
    scope := fun c => c.offender = .trader ∧ c.provision ≠ .otherRegulation
    exceptions := [dutyMeasuredException]
    deontic := .duty fun _ f => f ≤ km 20000 }

/-- ZP čl. 19 st. 6 (quoted above). Conditions: a tax or customs misdemeanour whose fine is measured by the duty due or the value of the goods
(`dutyMeasured` holds only of such provisions). Every kind of offender. -/
def taxCeiling : Norm Case Fine :=
  { source := zpSource "čl. 19 st. 6"
    enacted := 20070612
    scope := fun c => c.provision.dutyMeasured = true
    deontic := .duty fun _ f => f ≤ km 200000 }

/-- The other reading of st. 6: its ceiling holds for every tax and customs fine, however measured. -/
def taxCeilingAll : Norm Case Fine :=
  { taxCeiling with scope := fun c => c.provision.isTax = true }

/-! ## General theorems -/

/-- An earlier special law that collides with a later general law of the same order and rank is in genuine conflict with it, whatever clause on
priority the earlier law has. -/
theorem genuine_of_earlier_special {S C : Type} {a b : Norm S C} {s : S} (hc : Collide a b s)
    (hord : SameOrder a b) (hrank : SameRank a b) (hact : a.source.act ≠ b.source.act)
    (hpos : 0 < a.enacted) (hlt : a.enacted < b.enacted) (hspec : MoreSpecific a b) : GenuineConflict a b :=
  have h := unsettled_specialis_posterior (a := a) (b := b) ⟨hord, hrank, hspec⟩
    ⟨hord.symm, hrank.symm, hact.symm, hpos, hlt⟩
  ⟨s, hc, h.1, h.2⟩

/-- The other reading of the addressee: a limit that speaks to the legislator only asks nothing of the body that fines. -/
def legislatorOnly (n : Norm Case Fine) : Norm Case Fine :=
  { n with deontic := .duty fun _ _ => True }

/-- On that reading a fine some amount satisfies collides with no limit of čl. 19. -/
theorem no_conflict_if_legislator_only {a : Norm Case Fine} (limit : Norm Case Fine) (ok : Case → Fine → Prop)
    (hd : a.deontic = .duty ok ∨ a.deontic = .permission ok) (hsat : ∀ c, a.scope c → ∃ f, ok c f) :
    ¬ GenuineConflict a (legislatorOnly limit) := by
  intro ⟨c, ⟨ha, _, hcl⟩, _⟩
  rcases hd with hd | hd <;> rw [hd] at hcl
  · obtain ⟨f, hf⟩ := hsat c ha.1
    exact hcl f ⟨hf, trivial⟩
  · obtain ⟨_, _, hn⟩ := hcl
    exact hn trivial

/-! ## The indirect tax procedure law -/

def zpioSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o postupku indirektnog oporezivanja",
    gazette := "Službeni glasnik BiH 89/05, 100/13", article := article }

/-- ZPIO čl. 104 st. 2 and 3: no misdemeanour, or no liability. -/
def excusedException : Exception Case :=
  { source := zpioSource "čl. 104 st. 2 i 3", holds := fun c => c.excused = true }

/-- ZPIO čl. 2 st. 2 (quoted above), against ZP. -/
def zpioClause (src : Source) : Prop := src.act = "Zakon o prekršajima"

/-- 2 % of the turnover (in KM), not under 10.000 and not over 500.000 KM. 2 % of `t` KM is `2 * t` fening. -/
def turnoverFine (t : Nat) : Fine := ⟨max 1000000 (min (2 * t) 50000000)⟩

/-- ZPIO čl. 121 st. 4 with st. 1 (quoted above). Condition: obstruction; every kind of offender. The amount is fixed by the formula. Čl. 112 (half of
the sanction) needs full cooperation, so it never meets this offence. -/
def cl121 : Norm Case Fine :=
  { source := zpioSource "čl. 121 st. 4"
    enacted := 20051231
    scope := fun c => c.provision = .obstruction
    exceptions := [excusedException]
    overrides := zpioClause
    deontic := .duty fun c f => f = turnoverFine c.turnover }

/-! ## The finding -/

/-- A company with a turnover of 15.000.000 KM in the previous year that obstructs the Authority. -/
def witness : Case := { offender := .legal, provision := .obstruction, turnover := 15000000 }

theorem applies_cl121 : cl121.applies witness := ⟨rfl, by simp [cl121, excusedException, witness]⟩

theorem collide_at_witness : Collide cl121 ceiling witness :=
  ⟨applies_cl121,
    ⟨fun h => Provision.noConfusion h,
      by simp [ceiling, traderException, dutyMeasuredException, witness, Provision.dutyMeasured]⟩,
    fun f ⟨h, h'⟩ => by
      subst h
      exact absurd h' (by decide)⟩

theorem narrower : MoreSpecific cl121 ceiling :=
  ⟨fun _ h he => Provision.noConfusion (h.symm.trans he),
    { witness with provision := .otherLaw }, fun h => Provision.noConfusion h, fun h => Provision.noConfusion h⟩

/-- The witness in words: a company whose turnover in the previous year was 15.000.000 KM refuses the Authority's officers the documents they ask for
(ZPIO čl. 121 st. 3 tač. a). Čl. 121 st. 4 fixes the fine at 300.000 KM; under ZP čl. 19 st. 3 the fine of a legal person laid down by a law is at most
200.000 KM. No amount honours both. -/
theorem conflict : GenuineConflict cl121 ceiling :=
  genuine_of_earlier_special collide_at_witness rfl rfl (by decide) (by decide) (by decide) narrower

/-- The result is the same if st. 6, not st. 3, holds the ceiling for every tax fine. -/
theorem conflict_if_st6_for_all_tax_fines : GenuineConflict cl121 taxCeilingAll :=
  genuine_of_earlier_special (s := witness)
    ⟨applies_cl121, Norm.applies_of_no_exceptions rfl rfl, fun f ⟨h, h'⟩ => by
      subst h
      exact absurd h' (by decide)⟩
    rfl rfl (by decide) (by decide) (by decide)
    ⟨fun c h => by
        have h' : c.provision = .obstruction := h
        show c.provision.isTax = true
        rw [h']; rfl,
      { witness with provision := .otherTaxMeasured }, rfl, fun h => Provision.noConfusion h⟩

/-- Up to a turnover of 10.000.000 KM the fine of čl. 121 is within the limit for a legal person. -/
theorem within_limit_up_to {t : Nat} (h : t ≤ 10000000) : turnoverFine t ≤ km 200000 := by
  show max 1000000 (min (2 * t) 50000000) ≤ 200000 * 100 + 0
  omega

/-- If čl. 19 speaks to the legislator only, nothing collides. -/
theorem no_conflict_legislator (limit : Norm Case Fine) : ¬ GenuineConflict cl121 (legislatorOnly limit) :=
  no_conflict_if_legislator_only limit _ (Or.inl rfl) fun c _ => ⟨turnoverFine c.turnover, rfl⟩

end BihLaw.Findings.Bih3196
