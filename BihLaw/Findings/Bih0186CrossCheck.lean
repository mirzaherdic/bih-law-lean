import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0186, cross-check (MH-442)

Second formalization, written without reading `BihLaw.Findings.Bih0186` or the finding's
explanation (docs/method.md, "Cross-check"). Written from the claim and the text in
`corpus/rs/zakon-o-obaveznom-zdravstvenom-osiguranju/` and
`corpus/rs/pravilnik-o-postupku-odobravanja-lijecenja-izvan-republike-srpske-i-nacinu-ostvarivanja-zdravstvene-zastite-u-inostranstvu/`.

**The law.** Zakon o obaveznom zdravstvenom osiguranju (Službeni glasnik Republike Srpske 93/22,
132/22, 67/26; no official consolidated text; čl. 68 as 93/22 enacted it, čl. 62 as 67/26 čl. 27
replaced it, čl. 64 with 67/26 čl. 28):

* čl. 62 st. 1: "Osiguranom licu se može na teret sredstava obaveznog zdravstvenog osiguranja odobriti
  liječenje i/ili sprovođenje dijagnostičkih postupaka u zdravstvenoj ustanovi izvan Republike nakon
  što su iscrpljene sve mogućnosti liječenja i dijagnostike u zdravstvenom sistemu Republike."
* čl. 64 st. 2: the Commission assesses "osnovanosti prijedloga, te ukoliko je prijedlog osnovan,
  određuje zdravstvenu ustanovu … u kojoj se osiguranom licu odobrava liječenje".
* čl. 66 st. 4 (prolonged treatment): "Fond nije obavezan platiti troškove produženog liječenja
  ukoliko zdravstvena ustanova izvan Republike ne podnese prijedlog na način i u roku iz stava 1."
* čl. 68 st. 1: "Zdravstvena ustanova tercijarnog nivoa u hitnim slučajevima van radnog vremena Fonda
  može uputiti osigurano lice u zdravstvenu ustanovu izvan Republike iz člana 62. ovog zakona."
* čl. 68 st. 2: "… zdravstvena ustanova bez odlaganja, a najkasnije u roku od tri dana podnosi Fondu
  prijedlog za odobravanje liječenja izvan Republike u skladu sa ovim zakonom."
* čl. 68 st. 4: "Ukoliko Fond u postupku po prijedlogu iz stava 2. ovog člana utvrdi da upućivanje na
  liječenje od strane zdravstvene ustanove nije bilo opravdano, troškove liječenja snosi zdravstvena
  ustanova koja je uputila osigurano lice na liječenje izvan Republike."
* čl. 68 st. 5: "Po prijedlogu iz stava 2. ovog člana se odlučuje u postupku koji je propisan članom 64."

**The bylaw.** Правилник о поступку одобравања лијечења изван Републике Српске и начину остваривања
здравствене заштите у иностранству (Službeni glasnik Republike Srpske 106/23; no amendment), of the
Minister under ZZO čl. 57 st. 4 (which delegates the procedure of approval and the kinds of illness, not
who bears costs):

* čl. 14 st. 1: "У хитним случајевима виталне угрожености пацијента и ван радног времена Фонда конзилијум
  здравствене установе секундарног или терцијарног нивоа може упутити осигурано лице у здравствену
  установу изван Републике, у складу са чланом 3. овог правилника."
* čl. 14 st. 2: the referring institution "без одлагања, а најкасније у року од три дана, доставља Фонду
  приједлог".
* čl. 14 st. 4: "Уколико здравствена установа из става 1. овог члана Фонду не достави приједлог у року
  од три дана или уколико Фонд у поступку по приједлогу из става 2. овог члана утврди да упућивање на
  лијечење од здравствене установе није било оправдано и у складу са чланом 3. овог правилника,
  трошкове лијечења сноси здравствена установа која је упутила осигурано лице на лијечење изван
  Републике."

**The collision.** Outside the Fund's working hours, the consilium of a tertiary-level hospital in RS
refers a patient whose life is at risk to a hospital outside RS. It sends the Fund its proposal on the
fifth day. The Fund, deciding the proposal under čl. 64, finds the referral justified. The bylaw puts
the costs of treatment on the referring hospital because the proposal came after three days; the law
shifts them to the hospital only where the Fund finds the referral unjustified, and otherwise the
justified treatment is approved at the expense of compulsory health insurance (čl. 62 st. 1, čl. 64
st. 2, čl. 68 st. 5). Who bears the costs is one conduct: no conduct honours both. A bylaw against its
law, neither yielding: genuine (`conflict`, resting on the Fund's finding, an `OpenTerm`).

**Readings.**

* The law's duty is read *a contrario* from čl. 68 st. 4 with st. 2, st. 5, čl. 62 st. 1 and čl. 64
  st. 2: the late proposal is still a proposal "iz stava 2" decided under čl. 64, the law names one
  ground for shifting the costs (the referral was not justified), and a justified proposal is approved
  "na teret sredstava obaveznog zdravstvenog osiguranja". The law knows a sanction for a late proposal
  where it wants one (čl. 66 st. 4, prolonged treatment) and writes none in čl. 68. That the costs are
  then not on the referring institution is this reading, not words of the law.
* Whether the referral was justified is the Fund's finding (its Commission, čl. 64, čl. 68 st. 5) on
  medical grounds the law does not list: an `OpenTerm` (`justified`), taken as determined in the
  witness. The bylaw's own test ("оправдано и у складу са чланом 3.") is a second `OpenTerm`
  (`bylawJustified`) in its second ground; the theorem does not rest on it, since the first ground (no
  proposal within three days) covers the witness by itself.
* "не достави приједлог у року од три дана" covers a proposal sent after three days and none at all;
  the law's norm needs a proposal (st. 4 works "u postupku po prijedlogu"), so the witness has one, late.
  Days are counted from the referral; the fifth day is late on any count.
* Scope: the law speaks of a tertiary-level institution "u hitnim slučajevima"; the bylaw of a
  consilium of a secondary- or tertiary-level institution "у хитним случајевима виталне угрожености".
  The witness is in both (tertiary, its consilium, a life-threatening emergency); whether an emergency
  is life-threatening is part of the medical documentation the Fund checks (čl. 68 st. 3), not
  disputed in the witness.
* "у складу са чланом 3." in the bylaw's st. 1 says how the referral must be made; st. 4 itself
  sanctions referrals not made so, so it is not a condition of st. 4 applying.
* No clause of the law lets the bylaw add grounds for shifting costs, and neither claims priority: no
  `yields`/`overrides`. Both have governed together since 106/23 entered into force (eighth day after
  publication, čl. 29); čl. 68 is unchanged since 93/22.
-/

namespace BihLaw.Findings.Bih0186CrossCheck

open BihLaw

/-- Level of the referring health institution. -/
inductive Level where
  | primary
  | secondary
  | tertiary
  deriving Repr, DecidableEq

/-- An emergency referral of an insured person to a health institution outside RS. -/
structure Situation where
  level : Level
  /-- the referral was made by the institution's consilium -/
  byConsilium : Bool
  /-- an emergency ("hitni slučaj") -/
  emergency : Bool
  /-- the patient's life is at risk ("виталне угрожености") -/
  vitalThreat : Bool
  /-- outside the Fund's working hours -/
  outsideFundHours : Bool
  /-- the insured person was referred to a health institution outside RS -/
  referredOutsideRS : Bool
  /-- the day, counted from the referral, on which the proposal reached the Fund; `none`: never -/
  proposalDay : Option Nat
  deriving Repr, DecidableEq

/-- Who bears the costs of the treatment outside RS. -/
inductive Bearer where
  /-- the compulsory health insurance funds (the Fund) -/
  | compulsoryInsurance
  /-- the institution that referred the insured person -/
  | referringInstitution
  /-- the insured person -/
  | insuredPerson
  deriving Repr, DecidableEq

structure Conduct where
  bearer : Bearer
  deriving Repr, DecidableEq

def zzoSrc (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o obaveznom zdravstvenom osiguranju",
    gazette := "Službeni glasnik Republike Srpske 93/22, 132/22, 67/26", article }

def pravSrc (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw,
    act := "Правилник о поступку одобравања лијечења изван Републике Српске и начину остваривања здравствене заштите у иностранству",
    gazette := "Službeni glasnik Republike Srpske 106/23", article }

/-- The proposal was not delivered within three days (late, or never). -/
def notWithinThreeDays (s : Situation) : Prop :=
  match s.proposalDay with
  | none => True
  | some d => 3 < d

/-- ZZO čl. 68 st. 4: "Ukoliko Fond … utvrdi da upućivanje na liječenje od strane zdravstvene ustanove
nije bilo opravdano". `Holds` means the Fund, deciding the proposal under čl. 64, finds the referral
justified (does not find it unjustified). -/
def justified : OpenTerm Situation :=
  { term := "utvrdi da upućivanje na liječenje od strane zdravstvene ustanove nije bilo opravdano",
    source := zzoSrc "čl. 68 st. 4",
    decidedBy := "the Fund: its Komisija stručno-medicinskih konsultanata and the head of the branch (čl. 64, čl. 68 st. 5), on appeal the director of the Fund",
    why := "whether an emergency referral abroad was justified is a medical assessment; the law gives no criteria beyond čl. 62 and čl. 68 st. 3" }

/-- ZZO čl. 68 st. 4 read *a contrario*, with st. 1, 2, 5, čl. 62 st. 1 and čl. 64 st. 2.
Conditions: "Zdravstvena ustanova tercijarnog nivoa u hitnim slučajevima van radnog vremena Fonda"
referred "osigurano lice u zdravstvenu ustanovu izvan Republike"; a "prijedlog iz stava 2." reached the
Fund; the Fund did not find "da upućivanje … nije bilo opravdano". Duty: the treatment is "na teret
sredstava obaveznog zdravstvenog osiguranja", not on the referring institution. -/
def lawFundBears : Norm Situation Conduct :=
  { source := zzoSrc "čl. 68 st. 4 (a contrario); čl. 68 st. 1, 2, 5; čl. 62 st. 1; čl. 64 st. 2",
    scope := fun s => s.level = .tertiary ∧ s.emergency = true ∧ s.outsideFundHours = true ∧
      s.referredOutsideRS = true ∧ s.proposalDay.isSome = true ∧ justified.Holds s,
    deontic := .duty fun _ c => c.bearer = .compulsoryInsurance }

/-- Pravilnik čl. 14 st. 4: "Фонд … утврди да упућивање на лијечење од здравствене установе није било
оправдано и у складу са чланом 3. овог правилника". `Holds` means the Fund finds the referral justified
and made in accordance with čl. 3 (options in RS exhausted). -/
def bylawJustified : OpenTerm Situation :=
  { term := "утврди да упућивање на лијечење од здравствене установе није било оправдано и у складу са чланом 3. овог правилника",
    source := pravSrc "čl. 14 st. 4",
    decidedBy := "the Fund: the Commission of čl. 9 st. 1 (čl. 14 st. 5) and the head of the branch",
    why := "whether the referral was justified and the options in RS exhausted (čl. 3) is a medical assessment without criteria in the text" }

/-- Pravilnik čl. 14 st. 4, with st. 1 and 2. Conditions: "У хитним случајевима виталне угрожености
пацијента и ван радног времена Фонда конзилијум здравствене установе секундарног или терцијарног
нивоа" referred "осигурано лице у здравствену установу изван Републике", and either the institution
"не достави приједлог у року од три дана" or the Fund finds the referral "није било оправдано и у
складу са чланом 3.". Duty: "трошкове лијечења сноси здравствена установа која је упутила осигурано
лице". -/
def bylawInstitutionBears : Norm Situation Conduct :=
  { source := pravSrc "čl. 14 st. 4; čl. 14 st. 1; čl. 14 st. 2",
    scope := fun s => (s.level = .secondary ∨ s.level = .tertiary) ∧ s.byConsilium = true ∧
      s.emergency = true ∧ s.vitalThreat = true ∧ s.outsideFundHours = true ∧
      s.referredOutsideRS = true ∧ (notWithinThreeDays s ∨ ¬ bylawJustified.Holds s),
    deontic := .duty fun _ c => c.bearer = .referringInstitution }

/-- The witness: outside the Fund's hours, a tertiary hospital's consilium refers a patient whose life
is at risk to a hospital outside RS and sends the proposal on the fifth day. -/
def witness : Situation :=
  { level := .tertiary, byConsilium := true, emergency := true, vitalThreat := true,
    outsideFundHours := true, referredOutsideRS := true, proposalDay := some 5 }

/-- A bylaw against its law, neither yielding: not settled either way. -/
theorem unsettled :
    ¬ Settled lawFundBears bylawInstitutionBears ∧ ¬ Settled bylawInstitutionBears lawFundBears :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- The bylaw governs the witness whatever the Fund finds. -/
theorem bylaw_applies : bylawInstitutionBears.applies witness :=
  Norm.applies_of_no_exceptions rfl
    ⟨Or.inr rfl, rfl, rfl, rfl, rfl, rfl, Or.inl (show 3 < 5 by decide)⟩

/-- A tertiary hospital's consilium refers a patient whose life is at risk outside RS, out of the
Fund's hours, and sends the proposal on the fifth day; the Fund finds the referral justified. The law
(čl. 68 st. 4 a contrario) has the treatment borne by compulsory insurance; the bylaw (čl. 14 st. 4)
has the referring hospital bear it. A genuine conflict if the Fund so finds. -/
theorem conflict (h : Determined [justified] witness) :
    GenuineConflict lawFundBears bylawInstitutionBears :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, rfl, h justified (List.Mem.head _)⟩,
      bylaw_applies,
      fun c ⟨h1, h2⟩ => by simp only at h1 h2; rw [h1] at h2; cases h2⟩,
    unsettled⟩

/-- Control: a proposal delivered within three days, on a referral the Fund finds justified and in
accordance with čl. 3, is no case of the bylaw's st. 4, so there is no collision. -/
theorem no_collision_in_time (s : Situation) (d : Nat) (hd : s.proposalDay = some d) (h3 : d ≤ 3)
    (hj : bylawJustified.Holds s) :
    ¬ Collide lawFundBears bylawInstitutionBears s := by
  intro hc
  rcases hc.2.1.1.2.2.2.2.2.2 with h | h
  · unfold notWithinThreeDays at h
    rw [hd] at h
    exact absurd h (by omega)
  · exact h hj

end BihLaw.Findings.Bih0186CrossCheck
