import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0186: the costs of an emergency referral outside RS on the referring institution because its proposal came after three days (rulebook 106/23 čl. 14 st. 4) vs approved treatment at the expense of insurance, shifted only where the referral was not justified (ZZO čl. 62 st. 1, čl. 68 st. 4)

Zakon o obaveznom zdravstvenom osiguranju (RS; Službeni glasnik Republike Srpske 93/22, 132/22, 67/26;
not an official consolidated text, the corpus's consolidation; čl. 62 as replaced and čl. 64 as changed by 67/26
(čl. 27, 28), čl. 66 and 68 the 93/22 text) and the Правилник о поступку одобравања лијечења изван Републике Српске и начину остваривања
здравствене заштите у иностранству (Službeni glasnik Republike Srpske 106/23, no amendment found), adopted by the
Minister of Health and Social Protection under ZZO čl. 57 st. 4 (its preamble). Formalized in MH-437.

The law. 'Osiguranom licu se može na teret sredstava obaveznog zdravstvenog osiguranja odobriti liječenje i/ili
sprovođenje dijagnostičkih postupaka u zdravstvenoj ustanovi izvan Republike nakon što su iscrpljene sve mogućnosti
liječenja i dijagnostike u zdravstvenom sistemu Republike' (čl. 62 st. 1). In emergencies: 'Zdravstvena ustanova
tercijarnog nivoa u hitnim slučajevima van radnog vremena Fonda može uputiti osigurano lice u zdravstvenu ustanovu
izvan Republike iz člana 62. ovog zakona' (čl. 68 st. 1); 'zdravstvena ustanova bez odlaganja, a najkasnije u roku
od tri dana podnosi Fondu prijedlog …' (st. 2); 'Ukoliko Fond u postupku po prijedlogu iz stava 2. ovog člana
utvrdi da upućivanje na liječenje od strane zdravstvene ustanove nije bilo opravdano, troškove liječenja snosi
zdravstvena ustanova koja je uputila osigurano lice na liječenje izvan Republike' (st. 4); the proposal is decided
'u postupku koji je propisan članom 64. ovog zakona' (st. 5): the commission weighs whether it is well founded and,
if so, sets the institution and length of treatment (čl. 64 st. 2), and the branch head decides (st. 5). The law
ties no cost consequence to a proposal after the third day; where it wants one, it says so (čl. 66 st. 4: 'Fond nije
obavezan platiti troškove produženog liječenja ukoliko zdravstvena ustanova izvan Republike ne podnese prijedlog na
način i u roku iz stava 1. ovog člana').

The rulebook čl. 14 st. 4: 'Уколико здравствена установа из става 1. овог члана Фонду не достави приједлог у року
од три дана или уколико Фонд у поступку по приједлогу из става 2. овог члана утврди да упућивање на лијечење од
здравствене установе није било оправдано и у складу са чланом 3. овог правилника, трошкове лијечења сноси
здравствена установа која је упутила осигурано лице на лијечење изван Републике.' Its st. 5 has the commission
weigh the proposal of st. 2, with no bar on a late one.

Modelling choices.
* Situation: a referral outside RS made without the Fund's prior approval: the referring institution's level,
  whether a consilium referred, whether it was an emergency, of vital threat, outside the Fund's working hours; the
  day (counted from the referral) on which the proposal reached the Fund; whether the Fund, deciding the proposal
  under čl. 64, approved the treatment; whether it found the referral not justified.
* Conduct: who bears the costs of the treatment: the funds of compulsory insurance (the Fund), or the referring
  institution.
* The law norm is čl. 62 st. 1 read with čl. 68 st. 5: treatment approved on the proposal is approved 'na teret
  sredstava obaveznog zdravstvenog osiguranja'. Its only written exception is čl. 68 st. 4 (an `Exception`). The
  law norm is kept to the referrals of čl. 68 st. 1 (tertiary level, emergency, outside the Fund's hours); this
  narrows the model only, and specialis does not reach across ranks.
* A proposal after the third day breaks the institution's duty under čl. 68 st. 2, but the law does not make it
  inadmissible: st. 5 has the Fund decide 'po prijedlogu iz stava 2.' with no time bar, as the rulebook's st. 5
  does. So the Fund may approve a late proposal, and the witness has it do so.
* No priority clause: the law does not leave the costs to the rulebook (čl. 57 st. 4–5 delegates the kinds of
  disease and the manner of care abroad), and the rulebook names no derogation.
-/

namespace BihLaw.Findings.Bih0186

/-- The level of the referring health institution. -/
inductive Level where
  | primary
  | secondary
  | tertiary
  deriving Repr, DecidableEq

/-- A referral of an insured person to a health institution outside RS without the Fund's prior approval. -/
structure Referral where
  /-- The level of the referring institution (ZZO čl. 68 st. 1; rulebook čl. 14 st. 1). -/
  level : Level
  /-- A consilium of the institution referred (rulebook čl. 14 st. 1). -/
  byConsilium : Bool
  /-- An emergency ('hitni slučajevi', 'хитним случајевима'). -/
  emergency : Bool
  /-- Of vital threat to the patient ('виталне угрожености', rulebook čl. 14 st. 1). -/
  vitalThreat : Bool
  /-- Outside the Fund's working hours ('van radnog vremena Fonda'). -/
  outsideFundHours : Bool
  /-- The day, counted from the referral, on which the proposal reached the Fund. -/
  proposalDay : Nat
  /-- The Fund, deciding on the proposal under ZZO čl. 64 (čl. 68 st. 5), approved the treatment. -/
  approved : Bool
  /-- The Fund found that the referral was not justified (ZZO čl. 68 st. 4; rulebook čl. 14 st. 4). -/
  foundUnjustified : Bool
  deriving Repr

/-- Who bears the costs of the treatment outside RS. -/
inductive Bearer where
  | insuranceFunds
  | referringInstitution
  deriving Repr, DecidableEq

def zzoSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o obaveznom zdravstvenom osiguranju",
    gazette := "Službeni glasnik Republike Srpske 93/22, 132/22, 67/26", article }

def rulebookSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw,
    act := "Правилник о поступку одобравања лијечења изван Републике Српске и начину остваривања здравствене заштите у иностранству",
    gazette := "Službeni glasnik Republike Srpske 106/23", article }

/-- ZZO čl. 68 st. 4: "Ukoliko Fond u postupku po prijedlogu iz stava 2. ovog člana utvrdi da upućivanje na
liječenje od strane zdravstvene ustanove nije bilo opravdano, troškove liječenja snosi zdravstvena ustanova koja je
uputila osigurano lice na liječenje izvan Republike." -/
def unjustified : Exception Referral :=
  { source := zzoSource "čl. 68 st. 4", holds := fun r => r.foundUnjustified = true }

/-- ZZO čl. 62 st. 1: "Osiguranom licu se može na teret sredstava obaveznog zdravstvenog osiguranja odobriti
liječenje i/ili sprovođenje dijagnostičkih postupaka u zdravstvenoj ustanovi izvan Republike …", with čl. 68 st. 1
("Zdravstvena ustanova tercijarnog nivoa u hitnim slučajevima van radnog vremena Fonda može uputiti osigurano lice
u zdravstvenu ustanovu izvan Republike iz člana 62. ovog zakona.") and st. 5 ("Po prijedlogu iz stava 2. ovog člana
se odlučuje u postupku koji je propisan članom 64. ovog zakona.").

Conditions encoded: a tertiary-level institution referred in an emergency outside the Fund's hours (čl. 68 st. 1),
and the Fund approved the treatment on its proposal (čl. 68 st. 5, čl. 64 st. 2, 5). Exception: the Fund found the
referral not justified (čl. 68 st. 4). Compliant: the costs are borne by the funds of compulsory insurance. -/
def lawInsurancePays : Norm Referral Bearer :=
  { source := zzoSource "čl. 62 st. 1, čl. 68 st. 1, 5"
    scope := fun r => r.level = .tertiary ∧ r.emergency = true ∧ r.outsideFundHours = true ∧ r.approved = true
    exceptions := [unjustified]
    deontic := .duty fun _ b => b = .insuranceFunds }

/-- Rulebook čl. 14 st. 4: "Уколико здравствена установа из става 1. овог члана Фонду не достави приједлог у року
од три дана или уколико Фонд … утврди да упућивање на лијечење од здравствене установе није било оправдано и у
складу са чланом 3. овог правилника, трошкове лијечења сноси здравствена установа која је упутила осигурано лице на
лијечење изван Републике.", with st. 1: "У хитним случајевима виталне угрожености пацијента и ван радног времена
Фонда конзилијум здравствене установе секундарног или терцијарног нивоа може упутити осигурано лице …".

Conditions encoded: a consilium of a secondary- or tertiary-level institution referred in an emergency of vital
threat outside the Fund's hours (st. 1), and the proposal did not reach the Fund within three days, or the Fund
found the referral not justified (st. 4, its two cases). Compliant: the referring institution bears the costs. -/
def rulebookInstitutionPays : Norm Referral Bearer :=
  { source := rulebookSource "čl. 14 st. 1, 4"
    scope := fun r => (r.level = .secondary ∨ r.level = .tertiary) ∧ r.byConsilium = true ∧
      r.emergency = true ∧ r.vitalThreat = true ∧ r.outsideFundHours = true ∧
      (3 < r.proposalDay ∨ r.foundUnjustified = true)
    deontic := .duty fun _ b => b = .referringInstitution }

/-- Witness: on a Friday night the consilium of the university clinical centre refers a patient in a
life-threatening condition, whom no RS institution can treat, to a contracted institution in Serbia. Its proposal
reaches the Fund on the fifth day; the commission finds it well founded and the branch head approves the treatment. -/
def witness : Referral :=
  { level := .tertiary, byConsilium := true, emergency := true, vitalThreat := true, outsideFundHours := true,
    proposalDay := 5, approved := true, foundUnjustified := false }

theorem collide : Collide rulebookInstitutionPays lawInsurancePays witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl
      ⟨Or.inr rfl, rfl, rfl, rfl, rfl, Or.inl (by decide)⟩, ?_, ?_⟩
  · refine ⟨⟨rfl, rfl, rfl, rfl⟩, ?_⟩
    intro e he
    simp only [lawInsurancePays, List.mem_singleton] at he
    subst he
    simp [unjustified, witness]
  · intro _ ⟨h1, h2⟩
    exact Bearer.noConfusion (h1.symm.trans h2)

/-- A proposal within three days, for a referral the Fund approved and found justified, does not collide: the
rulebook then does not shift the costs. -/
theorem no_collision_timely (r : Referral) (hd : r.proposalDay ≤ 3) (hj : r.foundUnjustified = false) :
    ¬ Collide rulebookInstitutionPays lawInsurancePays r := by
  intro ⟨⟨⟨_, _, _, _, _, h⟩, _⟩, _⟩
  rcases h with h | h
  · omega
  · rw [hj] at h; exact Bool.noConfusion h

/-- The witness in words: a tertiary-level consilium refers a patient in a life-threatening emergency outside
the Fund's hours, sends its proposal on the fifth day, and the Fund approves the treatment as justified. Under ZZO
čl. 62 st. 1 the approved treatment is at the expense of compulsory insurance, and čl. 68 st. 4 shifts the costs to
the institution only for a referral found not justified, which this one is not. Under rulebook čl. 14 st. 4 the
institution bears the costs because the proposal came after three days. Either the insurance funds pay (against the
rulebook) or the institution does (against the law). The rulebook is a bylaw of the law; neither yields to the
other, and specialis and posterior do not reach across ranks: the collision is genuine. -/
theorem conflict : GenuineConflict rulebookInstitutionPays lawInsurancePays :=
  ⟨witness, collide, unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- *Lex superior* decides which to apply: the law over the rulebook, wherever both govern. -/
theorem law_prevails (r : Referral) (ha : lawInsurancePays.applies r) (hb : rulebookInstitutionPays.applies r) :
    Prevails lawInsurancePays rulebookInstitutionPays r :=
  (superior_beats_posterior (a := lawInsurancePays) (b := rulebookInstitutionPays) rfl (by decide)
    (fun h => h) (fun h => h) ha hb).2

end BihLaw.Findings.Bih0186
