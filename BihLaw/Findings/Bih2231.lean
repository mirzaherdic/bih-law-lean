import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2231: unauthorised use of personal data from a computer database in gross breach of the law: up to six months (čl. 186 st. 2) vs up to one year (čl. 193 st. 1); by an official, three months to three years (čl. 186 st. 4) vs up to three years (čl. 193 st. 2)

Krivični zakon Federacije Bosne i Hercegovine (Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25;
36/03 with every amending act applied in corpus/, no official consolidated text). Formalized in MH-1618.

The law: 'Ko neovlašćeno prodre u kompjutorsku bazu osobnih podataka ili te podatke neovlašćeno koristi ili ih učini dostupnim drugoj osobi, kaznit će se zatvorom
do šest mjeseci.' (čl. 186 st. 2). 'Službena osoba koja učini krivično djelo iz st. 1. i 2. ovog člana u obavljanju službe, kaznit će se kaznom zatvora od tri mjeseca do tri
godine.' (čl. 186 st. 4). 'Ko grubo kršeći uvjete koji su propisani zakonom ili propisom donesenim na osnovu zakona prikuplja, obrađuje ili koristi osobne podatke fizičkih
osoba, kaznit će se kaznom zatvora do jedne godine.' (čl. 193 st. 1). 'Ako krivično djelo iz stava (1) ovog člana učini službena ili odgovorna osoba u vršenju službe ili
javnih ovlašćenja kaznit će se kaznom zatvora do tri godine.' (čl. 193 st. 2).

Modelling choices.
* Situation: the use of personal data, without an aim of gain or harm. With such an aim čl. 186 st. 3 and 5 set other ranges; those cases are left out for both norms.
* Neither article is special. Čl. 186 st. 2 needs data of a computer database, and only that the use is unauthorised; čl. 193 needs a gross breach of conditions set by a law or a
  regulation, and no computer database (a card file). A clerk who goes beyond what the employer allowed, where the law itself permits the use, falls under čl. 186 only; so does one
  whose breach is slight.
* 'Grubo kršeći' is an open term (`gross`): the act does not say when a breach is gross. The theorems take the court's determination as a hypothesis. It is about the breach
  (`Breach`), not about where the data are kept.
* The graver form takes the case from the lighter one inside each article: an official is judged under čl. 186 st. 4 and čl. 193 st. 2, not under čl. 186 st. 2 and čl. 193 st. 1.
* 'Do šest mjeseci' and 'do jedne godine' start at 30 days (čl. 43 st. 1), written as one month.
* One offence described twice, or two (čl. 54)? The act has no test. Read as one: the same person, the same use of the same data, the same harm (the victim's say over their data), and
  both articles stand in the chapter on the freedoms and rights of the person. Čl. 193 weighs how grave the breach is, not another harm.
  Were they two, each range would bound its own sentence and nothing would collide: `no_collision_if_two`.
* Not taken: that čl. 193, whose present text is later (58/25), has replaced čl. 186 st. 2 for gross breaches. Nothing in it says so (`no_collision_if_displaced`).
* A range is read as in BIH-0096: a permission to impose any sentence within it and a duty to stay within it (čl. 49 st. 1: 'Sud će učinitelju krivičnog
  djela odmjeriti kaznu u granicama koje su zakonom propisane za to krivično djelo'). As two duties only, overlapping ranges would not collide.
* Mitigation (čl. 50, 51) lowers a floor and never lifts a ceiling: the sentence of `conflict` is above a ceiling. The one of `conflict_official` is below a floor and supposes no
  particularly mitigating circumstances (čl. 50 tač. b).
* Priority: one act, so posterior does not order the two; neither provision names the other or gives way to it.
-/

namespace BihLaw.Findings.Bih2231

def kzSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Krivični zakon Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25", article }

/-- Conduct: the prison sentence determined for the act, in months. -/
abbrev Months := Nat

/-- How a use stands to the conditions for the use of personal data. -/
structure Breach where
  /-- It breaches conditions set by a law or by a regulation based on one (čl. 193 st. 1). -/
  breaksLaw : Bool
  /-- The law gives no ground for the use at all. -/
  noGround : Bool

/-- 'Grubo kršeći uvjete' (čl. 193 st. 1). -/
def gross : OpenTerm Breach :=
  { term := "grubo kršeći uvjete"
    source := kzSource "čl. 193 st. 1"
    decidedBy := "the court trying the offence"
    why := "the act does not say when a breach of the conditions for the use of personal data is gross" }

/-- A person intentionally uses personal data of natural persons, with no aim of gain or harm. -/
structure Case where
  /-- The data come from a computer database (čl. 186 st. 2). -/
  computerDatabase : Bool
  /-- The use is unauthorised (čl. 186 st. 2). -/
  unauthorised : Bool
  breach : Breach
  /-- The user is an official who acts in service (čl. 186 st. 4, čl. 193 st. 2). -/
  official : Bool
  /-- The user is a responsible person of a company, not an official, who acts in service (čl. 193 st. 2 only). -/
  responsible : Bool

/-- The use grossly breaches the conditions set by a law or a regulation based on one (čl. 193 st. 1). -/
def inGrossBreach (s : Case) : Prop := s.breach.breaksLaw = true ∧ gross.Holds s.breach

/-- čl. 193 st. 1, quoted above. Conditions encoded: use in gross breach, by someone who is neither an official nor a responsible person in service (st. 2). The court may impose any
sentence of the range. -/
def grossUse : Norm Case Months :=
  { source := kzSource "čl. 193 st. 1"
    scope := fun s => inGrossBreach s ∧ s.official = false ∧ s.responsible = false
    deontic := .permission fun _ m => 1 ≤ m ∧ m ≤ 12 }

/-- čl. 186 st. 2, quoted above. Conditions encoded: unauthorised use of data of a computer database, not by an official in service (st. 4). The court must stay within the range. -/
def databaseUse : Norm Case Months :=
  { source := kzSource "čl. 186 st. 2"
    scope := fun s => s.computerDatabase = true ∧ s.unauthorised = true ∧ s.official = false
    deontic := .duty fun _ m => 1 ≤ m ∧ m ≤ 6 }

/-- Witness: a clerk of a company looks up customers in its database and uses their data for a purpose for which there is no ground in the law. -/
def witness : Case :=
  { computerDatabase := true, unauthorised := true, breach := { breaksLaw := true, noGround := true }, official := false, responsible := false }

/-- The clerk uses a paper card file: čl. 193 only. -/
def cardFile : Case := { witness with computerDatabase := false }

/-- The law permits the use, the employer did not: čl. 186 only. -/
def againstOrders : Case := { witness with breach := { breaksLaw := false, noGround := false } }

/-- The witness in words: a clerk without powers of a responsible person uses customers' data from the company's database, with no right to and in gross breach of the law on data
protection. If the court finds the breach gross, čl. 193 st. 1 lets the court impose nine months; čl. 186 st. 2 forbids more than six for the same use. -/
theorem conflict (h : Determined [gross] witness.breach) : GenuineConflict grossUse databaseUse :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨⟨rfl, h _ (List.mem_singleton.2 rfl)⟩, rfl, rfl⟩,
      Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
      9, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := cardFile) ⟨⟨rfl, h _ (List.mem_singleton.2 rfl)⟩, rfl, rfl⟩ (fun h => Bool.noConfusion h.1))
      (not_moreSpecific_of (t := againstOrders) ⟨rfl, rfl, rfl⟩ (fun h => Bool.noConfusion h.1.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## An official in service -/

/-- čl. 193 st. 2, quoted above: an official or responsible person in service. -/
def grossUseInService : Norm Case Months :=
  { source := kzSource "čl. 193 st. 2"
    scope := fun s => inGrossBreach s ∧ (s.official = true ∨ s.responsible = true)
    deontic := .permission fun _ m => 1 ≤ m ∧ m ≤ 36 }

/-- čl. 186 st. 4, quoted above: an official in service. -/
def databaseUseInService : Norm Case Months :=
  { source := kzSource "čl. 186 st. 4"
    scope := fun s => s.computerDatabase = true ∧ s.unauthorised = true ∧ s.official = true
    deontic := .duty fun _ m => 3 ≤ m ∧ m ≤ 36 }

/-- An official of a registry does the same, with no mitigating circumstances. -/
def registrar : Case := { witness with official := true }

/-- Two months is allowed by čl. 193 st. 2 and below the floor of čl. 186 st. 4. -/
theorem conflict_official (h : Determined [gross] registrar.breach) : GenuineConflict grossUseInService databaseUseInService :=
  ⟨registrar,
    ⟨Norm.applies_of_no_exceptions rfl ⟨⟨rfl, h _ (List.mem_singleton.2 rfl)⟩, Or.inl rfl⟩,
      Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
      2, ⟨by decide, by decide⟩, fun h => absurd h.1 (by decide)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := { registrar with computerDatabase := false }) ⟨⟨rfl, h _ (List.mem_singleton.2 rfl)⟩, Or.inl rfl⟩ (fun h => Bool.noConfusion h.1))
      (not_moreSpecific_of (t := { registrar with breach := againstOrders.breach }) ⟨rfl, rfl, rfl⟩ (fun h => Bool.noConfusion h.1.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## The reading that čl. 193 displaces čl. 186 st. 2 -/

/-- čl. 186 st. 2 with an exception for gross breaches that the text does not state. -/
def databaseUseIfDisplaced : Norm Case Months :=
  { databaseUse with
    exceptions := [{ source := kzSource "čl. 193 st. 1", holds := fun s => inGrossBreach s }] }

/-- Not taken: with such an exception nothing would collide. -/
theorem no_collision_if_displaced (s : Case) : ¬ GenuineConflictAt grossUse databaseUseIfDisplaced s := by
  intro hg
  exact not_genuine_of_defeated (Or.inr ⟨_, List.Mem.head _, hg.1.1.1.1⟩) hg

/-! ## Were they two offences

Čl. 54 st. 1: 'Ako je počinitelj jednom radnjom ili s više radnji počinio više krivičnih djela za koja mu se istovremeno sudi, sud će najprije
utvrditi kazne za svako od tih krivičnih djela …'. -/

/-- The norm `n`, bounding only the sentence for its own offence (`mine`: `true` for the first of the two). -/
def ifTwo (mine : Bool) (n : Norm Case Months) : Norm Case (Bool × Months) :=
  { source := n.source
    scope := n.scope
    deontic := match n.deontic with
      | .permission p => .permission fun s f => f.1 = mine ∧ p s f.2
      | .duty d => .duty fun s f => f.1 = mine → d s f.2 }

/-- On the reading not taken nothing collides. -/
theorem no_collision_if_two (s : Case) : ¬ Collide (ifTwo true grossUse) (ifTwo false databaseUse) s := by
  intro ⟨_, _, _, ⟨h, _⟩, hn⟩
  exact hn fun h' => Bool.noConfusion (h.symm.trans h')

end BihLaw.Findings.Bih2231
