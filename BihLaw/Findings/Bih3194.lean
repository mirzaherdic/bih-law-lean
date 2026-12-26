import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3194: indirect tax misdemeanour after four years: liability lasts five years (state Zakon o postupku indirektnog oporezivanja čl. 113 st. 1) vs prosecution barred after three at most (state Zakon o prekršajima čl. 22)

Formalized in MH-2200. This module also holds what BIH-3195 shares: the situation type, the periods and the general theorems.

**The procedure law** ("ZPIO"): Zakon o postupku indirektnog oporezivanja, Službeni glasnik BiH 89/05 (published 23. 12. 2005, in force on the eighth day,
čl. 149), 100/13 (which changed only čl. 10, 11 and 52).
* čl. 113 st. 1: 'Odgovornosti za prekršaje indirektnih poreza ugasit će se u slučaju smrti lica koje je prekršilo propis indirektnih poreza ili istekom
  perioda od pet godina od dana kada je počinjen prekršaj.'
* čl. 104 st. 1: 'Obveznicima indirektnih poreza … izreći će se sankcija za prekršaje po osnovu indirektnih poreza kada su za njih odgovorni.'
  Together: while the liability lasts, the sanction may (and shall) be imposed. The power is thus not inferred from čl. 113 alone.
* Taken out by other provisions: čl. 103 st. 3 (already sanctioned for the same act), čl. 104 st. 2 (acts that are not misdemeanours), čl. 104 st. 3
  (voluntary correction), čl. 105 st. 1 (the case is with the prosecutor or the criminal court) and st. 2 (a conviction for the same act), čl. 125 st. 2 and 127 st. 2, 4 (three months to start after an assessment, six to finish).
* čl. 108 st. 1: the misdemeanours of this 'ili bilo kojem drugom zakonu o indirektnim porezima'; st. 3 leaves customs to a separate law.

**The misdemeanour law** ("ZP"): Zakon o prekršajima, Službeni glasnik BiH 41/07 (published 4. 6. 2007), 18/12, 36/14, 81/15, 65/20.
* čl. 22 st. 1: 'Za prekršaj propisan zakonom ili drugim propisom Bosne i Hercegovine prekršajno gonjenje ne može se preduzeti kada od izvršenja prekršaja
  protekne': one year (fines up to 3.000 KM), two years (above). Its title: 'Zastarjelost pokretanja i vođenja postupka', so it bars conducting the case too.
* čl. 22 st. 2: 'Zakonom se mogu za određene prekršaje u oblasti poreza, carina, finansija, rada i zaštite na radu odrediti duži rokovi od rokova iz stava
  (1) ovog člana, ali ne duži od tri godine.'
* čl. 25 st. 2: each act of the authorised body to prosecute the offender interrupts the period, which starts anew (st. 3).
* The ZP counts indirect tax misdemeanours among those it governs: čl. 42 st. 6 and 44 st. 2 name them, čl. 22 st. 2 names taxes.

Modelling choices.
* Time in full months. Conduct: whether the body conducts the case and imposes a sanction, or does not.
* **Which period applies if five years cannot stand** (three years, or the one or two of st. 1) is left open: `conflict_for_any_period` holds for every
  period of at most three years. The main norm takes the longest a law may set, the reading most favourable to the ZPIO.
* **Čl. 22 st. 2 is worded for the legislator, st. 1 is not**: it says that prosecution 'ne može se preduzeti'. If st. 2 spoke to later laws only and
  left older, longer periods standing, nothing would collide (`no_conflict_if_older_periods_stand`). Read here otherwise, as čl. 19 (MH-1810): st. 1
  covers every misdemeanour of a law of BiH, st. 2 is its only exception, and a period of five years is outside it. An inference, no clause.
* Zakon o Upravi za indirektno oporezivanje čl. 68 (89/05) lets the Authority conduct the procedure under special laws until the entity laws are aligned.
  It speaks of the way the procedure is conducted, not of limitation, a matter of substantive law in the ZP (Poglavlje II).

**Priority.** One legal order, one rank. The ZPIO is narrower and earlier, the ZP general and later: *specialis* and *posterior* point opposite ways. The
clause of ZPIO čl. 2 st. 2 ('U slučaju da su odredbe drugih zakona u suprotnosti s odredbama ovog zakona, primjenjuju se odredbe ovog zakona') is
earlier than the ZP and does not withstand it (an inference, `docs/method/conflicts.md`, "Two laws that each claim priority"), so it is not in `overrides`.
At full strength it changes nothing (`conflict_with_clause`).
-/

namespace BihLaw.Findings.Bih3194

open BihLaw

/-- The field of the misdemeanour (ZP čl. 22 st. 2; ZPIO čl. 108). -/
inductive Field where
  /-- 'prekršaji indirektnih poreza', other than customs. -/
  | indirectTax
  /-- 'carine' (ZPIO čl. 108 st. 3: a separate law). -/
  | customs
  /-- 'finansije, rad i zaštita na radu' and other taxes. -/
  | financeOrLabour
  /-- Any other misdemeanour of a regulation of BiH. -/
  | other
  deriving Repr, DecidableEq

/-- A misdemeanour laid down by a regulation of BiH, on the day a sanction is considered. Times in full months. -/
structure Case where
  field : Field
  /-- The fine laid down is above 3.000 KM (ZP čl. 22 st. 1). -/
  above3000 : Bool
  /-- Since the misdemeanour was committed. -/
  elapsed : Nat
  /-- Since the last act that interrupted the period (ZP čl. 25 st. 2), or since it was committed. -/
  running : Nat
  /-- Time for which the period was suspended (ZPIO čl. 113 st. 2, 105 st. 4). -/
  suspended : Nat
  offenderAlive : Bool
  /-- A taxpayer or a subject of ZPIO čl. 18, responsible for the misdemeanour (ZPIO čl. 104 st. 1; added in MH-2400). -/
  responsible : Bool
  /-- ZPIO čl. 104 st. 2. -/
  notAMisdemeanour : Bool
  /-- ZPIO čl. 104 st. 3. -/
  corrected : Bool
  /-- ZPIO čl. 105 st. 1: the case is with the prosecutor or the criminal court (added in MH-2400). -/
  withProsecutor : Bool
  /-- ZPIO čl. 103 st. 3: already sanctioned for the same act (added in MH-2400). -/
  alreadySanctioned : Bool
  /-- ZPIO čl. 105 st. 2: convicted of a crime for the same act. -/
  convicted : Bool
  /-- ZPIO čl. 125 st. 2, 127 st. 2 and 4: the proceedings were not started or ended too late. -/
  procedureLate : Bool
  deriving Repr

inductive Step where
  /-- Conducts the proceedings and imposes a sanction. -/
  | sanction
  | refrain
  deriving Repr, DecidableEq

def zpioSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o postupku indirektnog oporezivanja",
    gazette := "Službeni glasnik BiH 89/05, 100/13", article := article }

def zpSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o prekršajima",
    gazette := "Službeni glasnik BiH 41/07, 18/12, 36/14, 81/15, 65/20", article := article }

/-- The cases other provisions of the ZPIO take out (quoted or named above). -/
def zpioExceptions : List (Exception Case) :=
  [{ source := zpioSource "čl. 104 st. 2", holds := fun c => c.notAMisdemeanour = true },
   { source := zpioSource "čl. 104 st. 3", holds := fun c => c.corrected = true },
   { source := zpioSource "čl. 105 st. 1", holds := fun c => c.withProsecutor = true },
   { source := zpioSource "čl. 103 st. 3", holds := fun c => c.alreadySanctioned = true },
   { source := zpioSource "čl. 105 st. 2", holds := fun c => c.convicted = true },
   { source := zpioSource "čl. 125 st. 2, čl. 127 st. 2 i 4", holds := fun c => c.procedureLate = true }]

/-- A sanction for an indirect tax misdemeanour while `inTime` holds. Conditions: an indirect tax misdemeanour, an offender who is
alive (or a legal person), and who is responsible for it (čl. 104 st. 1). -/
def zpioPower (article : String) (inTime : Case → Prop) : Norm Case Step :=
  { source := zpioSource article
    enacted := 20051231
    scope := fun c => c.field = .indirectTax ∧ c.offenderAlive = true ∧ c.responsible = true
    exceptions := zpioExceptions
    deontic := .permission fun c s => s = .sanction ∧ inTime c }

/-- ZPIO čl. 113 st. 1 with čl. 104 st. 1 (quoted above): a sanction within five years of the act. -/
def liability : Norm Case Step := zpioPower "čl. 113 st. 1" fun c => c.elapsed < 60

/-- The period of ZP čl. 22 st. 1, in months. -/
def basic (c : Case) : Nat := if c.above3000 then 24 else 12

/-- The longest period ZP čl. 22 allows: three years in the fields of st. 2, otherwise the period of st. 1. -/
def longest (c : Case) : Nat := if c.field = .other then basic c else 36

theorem basic_le (c : Case) : basic c ≤ 36 := by unfold basic; split <;> omega

theorem longest_le (c : Case) : longest c ≤ 36 := by
  unfold longest
  split
  · exact basic_le c
  · exact Nat.le_refl _

/-- A bar of the ZP on every misdemeanour of a regulation of BiH: a sanction only while `inTime` holds. In force on the eighth day after 4. 6. 2007 (čl. 49),
never changed since. -/
def zpBar (article : String) (inTime : Case → Prop) : Norm Case Step :=
  { source := zpSource article
    enacted := 20070612
    scope := fun _ => True
    deontic := .duty fun c s => s = .sanction → inTime c }

/-- ZP čl. 22 (with čl. 25 st. 2 and 3), for a period `p`: no sanction once the period, counted from the last interruption, has run out. -/
def barred (p : Case → Nat) : Norm Case Step := zpBar "čl. 22" fun c => c.running < p c

/-! ## General theorems -/

theorem narrower (a b : String) (f g : Case → Prop) : MoreSpecific (zpioPower a f) (zpBar b g) :=
  ⟨fun _ _ => trivial,
    { field := .other, above3000 := false, elapsed := 0, running := 0, suspended := 0, offenderAlive := true, responsible := true,
      notAMisdemeanour := false, corrected := false, withProsecutor := false, alreadySanctioned := false, convicted := false, procedureLate := false },
    trivial, fun h => Field.noConfusion h.1⟩

theorem later (a b : String) (f g : Case → Prop) : PrevailsBy .posterior (zpBar b g) (zpioPower a f) :=
  ⟨rfl, rfl, by simp [zpBar, zpioPower, zpSource, zpioSource], by simp [zpioPower], by simp [zpBar, zpioPower]⟩

/-- Where the ZPIO allows a sanction and the ZP bars it, the conflict is genuine: earlier special law against later general law. -/
theorem genuine (a b : String) (f g : Case → Prop) (c : Case) (happ : (zpioPower a f).applies c) (hf : f c) (hg : ¬ g c) :
    GenuineConflict (zpioPower a f) (zpBar b g) :=
  have h := unsettled_specialis_posterior (a := zpioPower a f) (b := zpBar b g) ⟨rfl, rfl, narrower a b f g⟩ (later a b f g)
  ⟨c, ⟨happ, Norm.applies_of_no_exceptions rfl trivial, .sanction, ⟨rfl, hf⟩, fun hs => hg (hs rfl)⟩, h.1, h.2⟩

/-- The clause of ZPIO čl. 2 st. 2 at full strength. -/
def withClause (n : Norm Case Step) : Norm Case Step := { n with overrides := fun src => src.act = "Zakon o prekršajima" }

/-- With that clause the rules still point both ways, *posterior* to the ZP. -/
theorem genuine_with_clause (a b : String) (f g : Case → Prop) (c : Case) (happ : (zpioPower a f).applies c) (hf : f c) (hg : ¬ g c) :
    GenuineConflict (withClause (zpioPower a f)) (zpBar b g) :=
  have h := unsettled_specialis_posterior (a := withClause (zpioPower a f)) (b := zpBar b g) ⟨rfl, rfl, narrower a b f g⟩ (later a b f g)
  ⟨c, ⟨happ, Norm.applies_of_no_exceptions rfl trivial, .sanction, ⟨rfl, hf⟩, fun hs => hg (hs rfl)⟩, h.1, h.2⟩

/-! ## The finding -/

/-- A false tax return found four years after it was filed; nothing was done in the case before, and the proceedings are started in time after the assessment. -/
def witness : Case :=
  { field := .indirectTax, above3000 := true, elapsed := 48, running := 48, suspended := 0, offenderAlive := true, responsible := true,
    notAMisdemeanour := false,
    corrected := false, withProsecutor := false, alreadySanctioned := false, convicted := false, procedureLate := false }

theorem witness_applies (a : String) (f : Case → Prop) : (zpioPower a f).applies witness :=
  ⟨⟨rfl, rfl, rfl⟩, by simp [zpioPower, zpioExceptions, witness]⟩

/-- The conflict for every period of at most three years. -/
theorem conflict_for_any_period (p : Case → Nat) (hp : ∀ c, p c ≤ 36) : GenuineConflict liability (barred p) :=
  genuine _ _ _ _ witness (witness_applies _ _) (by simp [witness])
    (by have := hp witness; simp only [witness] at *; omega)

/-- The witness in words: a taxpayer filed a return with false data four years ago and the Authority finds it now. Under ZPIO čl. 113 st. 1 the taxpayer is liable for one more
year and a sanction may be imposed; under ZP čl. 22 a tax misdemeanour may not be prosecuted after three years, the longest period a law may set. -/
theorem conflict : GenuineConflict liability (barred longest) := conflict_for_any_period longest longest_le

/-- The same with the period of ZP čl. 22 st. 1. -/
theorem conflict_basic : GenuineConflict liability (barred basic) := conflict_for_any_period basic basic_le

/-- The clause of ZPIO čl. 2 st. 2, if it counted against the later law, would not settle the pair. -/
theorem conflict_with_clause : GenuineConflict (withClause liability) (barred longest) :=
  genuine_with_clause _ _ _ _ witness (witness_applies _ _) (by simp [witness]) (by simp [witness, longest])

/-- The reading not taken: ZP čl. 22 st. 2 binds later laws only and leaves the longer periods of older laws standing. -/
def barredUnlessOlder : Norm Case Step :=
  { barred longest with
    exceptions := [{ source := zpSource "čl. 22 st. 2", holds := fun c => c.field = .indirectTax }] }

theorem no_conflict_if_older_periods_stand : ¬ GenuineConflict liability barredUnlessOlder :=
  fun ⟨_, hc, _⟩ => hc.2.1.2 { source := zpSource "čl. 22 st. 2", holds := fun c => c.field = .indirectTax }
    (List.mem_cons_self ..) hc.1.1.1

end BihLaw.Findings.Bih3194
