import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3194, cross-check (MH-2400)

Second formalization, written without reading `BihLaw.Findings.Bih3194` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-2400 and the texts in
`corpus/state/zakon-o-postupku-indirektnog-oporezivanja/` (Službeni glasnik BiH 89/05, 100/13; "ZPIO") and
`corpus/state/zakon-o-prekrsajima/` (Službeni glasnik BiH 41/07, 18/12, 36/14, 81/15, 65/20; "ZoP").

**The texts.**

* ZPIO čl. 113 st. 1: "Odgovornosti za prekršaje indirektnih poreza ugasit će se u slučaju smrti lica koje je prekršilo
  propis indirektnih poreza ili istekom perioda od pet godina od dana kada je počinjen prekršaj."
* ZPIO čl. 104 st. 1: "Obveznicima indirektnih poreza i subjektima navedenim u članu 18. ovog zakona izreći će se
  sankcija za prekršaje po osnovu indirektnih poreza kada su za njih odgovorni."
* ZPIO čl. 108 st. 1: these are acts "utvrđeni i sankcionirani u ovom ili bilo kojemm drugom zakonu o indirektnim
  porezima"; st. 3: "Prekršaji u carinskoj oblasti propisat će se posebnim zakonom."
* ZPIO čl. 2 st. 2: "U slučaju da su odredbe drugih zakona u suprotnosti s odredbama ovog zakona, primjenjuju se odredbe
  ovog zakona."
* ZoP čl. 22 st. 1: "Za prekršaj propisan zakonom ili drugim propisom Bosne i Hercegovine prekršajno gonjenje ne može se
  preduzeti kada od izvršenja prekršaja protekne:" one year (fine "do 3.000,00 KM"), or two (fine "većem od 3.000,00 KM").
* ZoP čl. 22 st. 2: "Zakonom se mogu za određene prekršaje u oblasti poreza, carina, finansija, rada i zaštite na radu
  odrediti duži rokovi od rokova iz stava (1) ovog člana, ali ne duži od tri godine."

**The conduct** is prosecuting: starting and conducting the proceeding that ends in a sanction (the heading of ZoP čl. 22 is
'Zastarjelost pokretanja i vođenja postupka'). ZPIO čl. 113 and 104 speak of liability and of the sanction, not of the
proceeding; no sanction can be imposed without one, so while liability lasts the authority may prosecute. That step is an
inference, as is reading čl. 22 st. 2 as a limit on the periods of older laws: st. 1 speaks to whoever prosecutes, and only a
period of at most three years takes a case out of it. `no_collision_if_older_periods_stand` is the other reading.

**Time** is in completed months from the day of the misdemeanour, the start of both periods. ZoP čl. 25 st. 2 and 3: each act of the
authorised body to prosecute the offender interrupts limitation, which then starts again (to twice the period at most). The first version of this
module left that out, and `collide_after_three_years` claimed too much; the comparison with the first module showed it (MH-2400),
and `monthsSinceInterruption` was added. In the witness nothing had interrupted it.

**Priority.** One legal order, one rank. For ZPIO: *lex specialis*, and the clause of čl. 2 st. 2. For ZoP: *lex posterior*
(it has no clause that other laws give way, and none that spares indirect taxes; its čl. 42 st. 6 and 44 st. 2 name indirect tax misdemeanours
as ones it governs). They point in opposite directions.
-/

namespace BihLaw.Findings.Bih3194CrossCheck

open BihLaw

/-- One misdemeanour, and the authority deciding whether to prosecute it. -/
structure Situation where
  /-- laid down by a law or other regulation of BiH (ZoP čl. 1, 4, 22 st. 1) -/
  ofBihRegulation : Bool
  /-- laid down by ZPIO or another law on indirect taxes (ZPIO čl. 108 st. 1), not a customs one (st. 3) -/
  indirectTax : Bool
  /-- the offender is an indirect tax payer or a subject of ZPIO čl. 18 (čl. 104 st. 1) -/
  payerOrArt18 : Bool
  /-- responsible for it: intent or negligence (čl. 104 st. 1, 108 st. 1) -/
  responsible : Bool
  offenderDead : Bool
  /-- completed months since the misdemeanour -/
  monthsSince : Nat
  /-- completed months since the last act that interrupted limitation (ZoP čl. 25 st. 2), or since the misdemeanour if none did -/
  monthsSinceInterruption : Nat
  /-- the prescribed fine is above 3.000 KM (ZoP čl. 22 st. 1 tač. b), otherwise tač. a -/
  fineOver3000 : Bool
  /-- a period of limitation, in months, that a law sets for this misdemeanour, if any -/
  periodByLaw : Option Nat
  /-- one of the grounds of čl. 104 st. 2 (force majeure, written UIO guidance, software error, …) -/
  notAMisdemeanour : Bool
  /-- the tax position was corrected voluntarily (čl. 104 st. 3) -/
  voluntarilyCorrected : Bool
  /-- the case is with the prosecutor or the criminal court (čl. 105 st. 1), or ended in a conviction (st. 2) -/
  criminalCase : Bool
  /-- already sanctioned for the same act (čl. 103 st. 3) -/
  alreadySanctioned : Bool
  /-- a sanctioning proceeding is barred by čl. 125 st. 2 (three months from the assessment) or čl. 127 st. 4 -/
  procedurallyBarred : Bool
  deriving DecidableEq, Repr

inductive Conduct where
  | prosecute
  | doNotProsecute
  deriving DecidableEq, Repr

def zpio (article : String) : Source :=
  { jurisdiction := .state, rank := .law
    act := "Zakon o postupku indirektnog oporezivanja"
    gazette := "Službeni glasnik BiH 89/05, 100/13"
    article }

def zop (article : String) : Source :=
  { jurisdiction := .state, rank := .law
    act := "Zakon o prekršajima"
    gazette := "Službeni glasnik BiH 41/07, 18/12, 36/14, 81/15, 65/20"
    article }

/-- ZPIO čl. 113 st. 1 with čl. 104 st. 1: liability lasts five years from the misdemeanour while the offender lives, and
the person liable is sanctioned. The cases other paragraphs take out are exceptions. `overrides`: čl. 2 st. 2. -/
def liableFiveYears : Norm Situation Conduct :=
  { source := zpio "čl. 113 st. 1; čl. 104 st. 1"
    enacted := 20051231
    scope := fun s => s.ofBihRegulation = true ∧ s.indirectTax = true ∧ s.payerOrArt18 = true ∧ s.responsible = true ∧
      s.offenderDead = false ∧ s.monthsSince < 60
    exceptions :=
      [ { source := zpio "čl. 104 st. 2", holds := fun s => s.notAMisdemeanour = true },
        { source := zpio "čl. 104 st. 3", holds := fun s => s.voluntarilyCorrected = true },
        { source := zpio "čl. 105 st. 1 i 2", holds := fun s => s.criminalCase = true },
        { source := zpio "čl. 103 st. 3", holds := fun s => s.alreadySanctioned = true },
        { source := zpio "čl. 125 st. 2; čl. 127 st. 4", holds := fun s => s.procedurallyBarred = true } ]
    overrides := fun src => src.act ≠ "Zakon o postupku indirektnog oporezivanja"
    deontic := .permission fun _ c => c = .prosecute }

/-- ZoP čl. 22 st. 1: one or two years, by the prescribed fine. -/
def basePeriod (s : Situation) : Nat := if s.fineOver3000 = true then 24 else 12

/-- ZoP čl. 22 with čl. 25 st. 2 and 3: prosecution is still open under st. 1, or under a longer period set by a law, of at most three years (st. 2). -/
def StillOpen (s : Situation) : Prop :=
  s.monthsSinceInterruption < basePeriod s ∨ ∃ p, s.periodByLaw = some p ∧ p ≤ 36 ∧ s.monthsSinceInterruption < p

/-- ZoP čl. 22 st. 1 and 2, for every misdemeanour of a regulation of BiH: no prosecution once the period has run. -/
def noProsecutionAfterPeriod : Norm Situation Conduct :=
  { source := zop "čl. 22 st. 1 i 2; čl. 25 st. 2 i 3"
    enacted := 20070612
    scope := fun s => s.ofBihRegulation = true
    deontic := .duty fun s c => c = .prosecute → StillOpen s }

/-- Wherever ZPIO keeps liability alive and three years have passed without an interruption, the two collide: whatever the fine and whatever
period any law has set. -/
theorem collide_after_three_years (s : Situation) (h : liableFiveYears.applies s) (h36 : 36 ≤ s.monthsSinceInterruption) :
    Collide liableFiveYears noProsecutionAfterPeriod s := by
  refine ⟨h, Norm.applies_of_no_exceptions rfl h.1.1, .prosecute, rfl, ?_⟩
  intro hc
  rcases hc rfl with hb | ⟨p, _, hp, hlt⟩
  · unfold basePeriod at hb
    split at hb <;> omega
  · omega

/-- A company did not pay 10.000 KM of value added tax in time and did not correct it (a fine of 10.000 to 15.000 KM, ZPIO čl. 115 st. 4 tač. b). Four years
have passed; there was no criminal case and no earlier proceeding. The only period set by a law is the five years of ZPIO. -/
def witness : Situation :=
  { ofBihRegulation := true, indirectTax := true, payerOrArt18 := true, responsible := true, offenderDead := false
    monthsSince := 48, monthsSinceInterruption := 48, fineOver3000 := true, periodByLaw := some 60, notAMisdemeanour := false
    voluntarilyCorrected := false, criminalCase := false, alreadySanctioned := false, procedurallyBarred := false }

theorem witness_liable : liableFiveYears.applies witness := by
  refine ⟨by simp [liableFiveYears, witness], ?_⟩
  intro e he
  simp only [liableFiveYears, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl | rfl | rfl | rfl <;> simp [witness]

theorem special : PrevailsBy .specialis liableFiveYears noProsecutionAfterPeriod :=
  ⟨rfl, rfl, fun _ h => h.1, { witness with indirectTax := false }, rfl, by simp [liableFiveYears, witness]⟩

theorem later : PrevailsBy .posterior noProsecutionAfterPeriod liableFiveYears := by
  refine ⟨rfl, rfl, ?_, ?_, ?_⟩ <;> simp [noProsecutionAfterPeriod, liableFiveYears, zop, zpio]

/-- The clause of ZPIO čl. 2 st. 2 points the same way as *lex specialis*. -/
theorem clause : PrevailsBy .express liableFiveYears noProsecutionAfterPeriod := by
  refine Or.inr ⟨?_, rfl, rfl⟩
  simp [liableFiveYears, noProsecutionAfterPeriod, zop]

/-- **BIH-3194.** In the witness, four years after the misdemeanour, ZPIO keeps the company liable, so it may be prosecuted and
sanctioned; ZoP forbids prosecution after two years, or three at the most where a law says so. ZPIO is special and has
a clause, ZoP is later: nothing settles it. -/
theorem conflict : GenuineConflict liableFiveYears noProsecutionAfterPeriod :=
  ⟨witness, collide_after_three_years witness witness_liable (by decide), unsettled_specialis_posterior special later⟩

/-- Control: ZoP čl. 22 read as leaving standing every longer period an older law had set, its three years addressed only to
later legislators. -/
def ifOlderPeriodsStand : Norm Situation Conduct :=
  { noProsecutionAfterPeriod with
    deontic := .duty fun s c => c = .prosecute →
      s.monthsSinceInterruption < basePeriod s ∨ ∃ p, s.periodByLaw = some p ∧ s.monthsSinceInterruption < p }

/-- On that reading nothing collides, since the five years of ZPIO are such a period. -/
theorem no_collision_if_older_periods_stand (s : Situation) (hp : s.periodByLaw = some 60)
    (hi : s.monthsSinceInterruption ≤ s.monthsSince) :
    ¬ Collide liableFiveYears ifOlderPeriodsStand s := by
  intro ⟨ha, _, c, _, hn⟩
  exact hn fun _ => Or.inr ⟨60, hp, Nat.lt_of_le_of_lt hi ha.1.2.2.2.2.2⟩

end BihLaw.Findings.Bih3194CrossCheck
