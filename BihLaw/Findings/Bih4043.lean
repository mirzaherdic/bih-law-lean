import BihLaw.Defeasible

/-!
# BIH-4043: physical protection in schools of Tuzla Canton: a school must procure it and conclude a framework agreement (decree čl. 7 st. 4, 3) vs a school may have it (school laws čl. 31a, 34a st. 1)

Formalized in MH-3543.

Laws (primary school law čl. 31a, secondary school law čl. 34a, the same words, both inserted by 12/23):
* st. 1: 'Школа може имати одговарајућу техничку и физичку заштиту.'
* st. 2: 'Ближи пропис о обезбјеђењу и провођењу одговарајуће техничке и физичке заштите у школи доноси Влада Кантона.'

Decree 15/23, adopted under st. 2, in force on adoption, 22. 8. 2023 (čl. 11), čl. 7:
* st. 1: 'U cilju postizanje većeg stepena sigurnosti i sigurnog okruženja, škola može sa agencijom za zaštitu ljudi i imovine koja ima odobrenje …, zaključiti ugovor o obavljanju poslova
  fizičke zaštite.'
* st. 3: 'Osiguranje zaštite iz stava (1) ovog člana vrši se u školskim objektima srednjih škola, centralnim objektima osnovnih škola i objektima područnih škola u kojima se realizuje
  nastava od I do IX razreda.'
* st. 4: 'Škola je dužna provesti odgovarajuće postupke javne nabavke za osiguranje fizičke zaštite i zaključiti okvirni sporazum na period utvrđen Zakonom o javnim nabavkama Bosne i Hercegovine.'
* st. 5: 'Izuzetno, do okončanja postupka iz stava (4) ovog člana, škola može provesti odgovarajući postupak javne nabavke i ugovoriti pružanje usluga fizičke zaštite, a u skladu sa
  raspoloživim finansijskim sredstvima, počev od 01.09.2023. godine.' It allows a contract in the meantime and lifts nothing of st. 4.

**Readings of the law** (`Reading`), as in BIH-4042. Taken: `choice`. Under `power` nothing collides (`no_collision_if_power`); under `delegated` the law gives way (`settled_if_delegated`).

**Reading of the decree** (`onlyIfChosen`). Taken: every school must procure (`false`). The other: st. 4 only says how a school proceeds that chose protection under st. 1; then nothing
collides (`no_collision_if_only_if_chosen`). For the reading taken:
* čl. 6 st. 6 uses the same words ('Škola može zaključiti ugovor … isključivo sa agencijom') beside the express duty of čl. 6 st. 4, so there 'može' names the partner of the contract, not whether there is one;
* st. 3 lists the buildings where protection 'vrši se', and st. 4 has no condition.
Against it: čl. 7 st. 1 has no 'isključivo' and gives an aim ('U cilju …'). No words decide.
-/

namespace BihLaw.Findings.Bih4043

open BihLaw

/-- A school of Tuzla Canton deciding on a guard for one of its buildings. -/
structure Situation where
  /-- a secondary school; if not, a primary school -/
  secondary : Bool
  /-- primary school: its central building -/
  centralBuilding : Bool
  /-- primary school: a branch school with teaching from grade I to IX -/
  branchGradesOneToNine : Bool
  /-- the day, as `YYYYMMDD` -/
  date : Nat

structure Conduct where
  /-- the school has physical protection -/
  guarded : Bool
  /-- the school carries out the procurement and concludes the framework agreement -/
  frameworkAgreement : Bool

/-- What st. 1 and 2 of čl. 31a and 34a leave to the school. -/
inductive Reading where
  | choice
  | power
  | delegated

def decree (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .bylaw
    act := "Uredba o osiguranju i provođenju odgovarajuće tehničke i fizičke zaštite u osnovnim i srednjim školama Tuzlanskog kantona"
    gazette := "Službene novine Tuzlanskog kantona 15/23", article }

def primaryLaw : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law, act := "Закон о основном одгоју и образовању"
    gazette := "Službene novine Tuzlanskog kantona 10/20 – prečišćeni tekst, 8/21, 11/21, 22/21, 5/22, 6/22 – presuda Ustavnog suda FBiH U-31/21, 10/22, 11/22, 9/23 – presuda Ustavnog suda FBiH U-25/22, 12/23, 5/25"
    article := "čl. 31a st. 1" }

def secondaryLaw : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law, act := "Закон о средњем образовању и одгоју"
    gazette := "Službene novine Tuzlanskog kantona 10/20 – prečišćeni tekst, 11/20, 8/21, 11/21, 22/21, 5/22, 10/22, 11/22, 9/23, 12/23, 5/25, 18/25"
    article := "čl. 34a st. 1" }

/-- Čl. 31a (`sec = false`) and čl. 34a (`sec = true`), quoted above. They do not say how protection is obtained, so the permission to have it is taken only with the framework agreement:
what the law may allow beside the decree on the way of getting it is not used here. `yields` only under the reading `delegated`, from st. 2. -/
def mayHave (r : Reading) (sec : Bool) : Norm Situation Conduct :=
  { source := if sec = true then secondaryLaw else primaryLaw
    scope := fun s => s.secondary = sec
    yields := fun src => r = .delegated ∧ src.act = (decree "").act
    deontic := .permission fun _ c =>
      (c.guarded = true ∧ c.frameworkAgreement = true) ∨ (r ≠ .power ∧ c.guarded = false) }

/-- Decree čl. 7 st. 4, for the buildings of st. 3 (quoted above). -/
def mustProcure (onlyIfChosen : Bool) : Norm Situation Conduct :=
  { source := decree "čl. 7 st. 4", enacted := 20230822
    scope := fun s => 20230822 ≤ s.date ∧ (s.secondary = true ∨ s.centralBuilding = true ∨ s.branchGradesOneToNine = true)
    deontic := .duty fun _ c => (onlyIfChosen = true → c.guarded = true) → c.frameworkAgreement = true }

/-- The main building of a school, today. -/
def mainBuilding (sec : Bool) : Situation :=
  { secondary := sec, centralBuilding := true, branchGradesOneToNine := false, date := 20270102 }

/-- The school decides not to have a guard and procures nothing. -/
def noGuard : Conduct := { guarded := false, frameworkAgreement := false }

theorem rank_law (r : Reading) (sec : Bool) : (mayHave r sec).source.rank = .law := by
  cases sec <;> rfl

theorem decree_applies (sec b : Bool) : (mustProcure b).applies (mainBuilding sec) :=
  Norm.applies_of_no_exceptions rfl ⟨by show 20230822 ≤ 20270102; decide, Or.inr (Or.inl rfl)⟩

theorem conflict_for (sec : Bool) : GenuineConflict (mayHave .choice sec) (mustProcure false) :=
  ⟨mainBuilding sec,
    ⟨Norm.applies_of_no_exceptions rfl rfl, decree_applies sec false, noGuard, Or.inr ⟨fun h => Reading.noConfusion h, rfl⟩,
      fun h => Bool.noConfusion (h fun e => Bool.noConfusion e)⟩,
    unsettled_of_rank_ne (by rw [rank_law]; show Rank.law ≠ Rank.bylaw; decide) (fun h => Reading.noConfusion h.1) (fun h => h)⟩

/-- A primary school decides not to engage a guard for its central building. Čl. 31a st. 1 leaves that to it; čl. 7 st. 4 of the decree obliges it to run the procurement and conclude a
framework agreement. A bylaw against the law it was issued under: no rule reconciles them. -/
theorem conflict : GenuineConflict (mayHave .choice false) (mustProcure false) := conflict_for false

/-- The same for a secondary school under čl. 34a st. 1. -/
theorem conflict_secondary : GenuineConflict (mayHave .choice true) (mustProcure false) := conflict_for true

/-- The law is the norm to apply. -/
theorem law_prevails : Prevails (mayHave .choice false) (mustProcure false) (mainBuilding false) :=
  (superior_beats_posterior (a := mayHave .choice false) (b := mustProcure false) (s := mainBuilding false) rfl
    (by show Rank.Above .law .bylaw; decide) (fun h => Reading.noConfusion h.1) (fun h => h)
    (Norm.applies_of_no_exceptions rfl rfl) (decree_applies false false)).2

/-! ## Controls -/

/-- If čl. 7 st. 4 binds only a school that chose protection, nothing collides, whatever the law means. -/
theorem no_collision_if_only_if_chosen (r : Reading) (sec : Bool) (s : Situation) : ¬ Collide (mayHave r sec) (mustProcure true) s := by
  intro ⟨_, _, c, hp, hn⟩
  apply hn
  intro hg
  cases hp with
  | inl h => exact h.2
  | inr h => exact absurd (hg rfl) (by rw [h.2]; decide)

/-- If st. 1 of the law only allows protection, nothing collides. -/
theorem no_collision_if_power (sec b : Bool) (s : Situation) : ¬ Collide (mayHave .power sec) (mustProcure b) s := by
  intro ⟨_, _, c, hp, hn⟩
  cases hp with
  | inl h => exact hn fun _ => h.2
  | inr h => exact h.1 rfl

/-- If st. 2 also lets the Government say whether a school must have protection, the law gives way to the decree. -/
theorem settled_if_delegated (sec b : Bool) : Settled (mustProcure b) (mayHave .delegated sec) := by
  have hy : (mayHave .delegated sec).yields (mustProcure b).source := ⟨rfl, rfl⟩
  have hr : (mayHave .delegated sec).source.rank ≠ (mustProcure b).source.rank := by
    rw [rank_law]; show Rank.law ≠ Rank.bylaw; decide
  refine ⟨⟨.express, rfl, Or.inl hy⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact hr hp.2.1
  | posterior => exact hr hp.2.1
  | superior => exact hp.2 hy
  | express =>
    cases hp with
    | inl h => exact h
    | inr h => exact h.1

end BihLaw.Findings.Bih4043
