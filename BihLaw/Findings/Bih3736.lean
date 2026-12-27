import BihLaw.Findings.Bih3727

/-!
# BIH-3736 (rejected): Brčko legal person that prevents its workers from striking: 500 to 5.000 KM (Zakon o štrajku čl. 14 st. 1 tač. a) vs 1.000 to 3.000 KM (Zakon o radu čl. 173 st. 1 tač. ssss)

Rejected in MH-2471: no reading of the two items that the laws support leaves a genuine conflict.

* Strike law (3/06) čl. 14 st. 1: 'Novčanom kaznom u iznosu od 500 do 5.000 KM kaznit će se za prekršaj preduzeće ili drugo pravno lice: a) ako uposlenike sprječava da učestvuju u štrajku suprotno
  članu 2 ovog zakona'.
* Labour law (34/19, in force since 1. 1. 2020, čl. 181) čl. 173 st. 1: 'Novčanom kaznom od 1.000,00 KM do 3.000,00 KM, kaznit će se za prekršaj poslodavac – pravno lice ako: … ssss) onemogući pravo na
  štrajk i učestvovanje u štrajku u skladu s članom 163 ovog zakona'.
* Labour law čl. 1: 'Ovim zakonom propisuju se prava, obaveze i odgovornosti iz radnog odnosa i drugi odnosi po osnovu rada …, ako posebnim zakonom nije drugačije određeno.' Čl. 162 st. 2: 'Štrajk se
  može organizovati samo u skladu s propisima o štrajku …'.

How the two items stand to each other is open. In each case nothing is left:
1. **The labour item is wider** (it also covers preventing the organisation of a strike). Then the strike law's item is the narrower, special rule on strikes, and čl. 1 of the labour law makes room for it
   (`not_genuine`). That the clause also reaches the penal articles is an inference: čl. 1 speaks of the whole law. Without it the conflict would be genuine (`genuine_if_clause_leaves_out_fines`).
2. **Both have the same cases.** Then neither is special, and the later labour law prevails (`settled_if_same_cases`).
3. **They punish breaches of two rules** (čl. 2 of the strike law; čl. 163 of the labour law, which forbids putting strikers at a disadvantage and forcing anyone to strike). Then there are two misdemeanours, and
   a fine is fixed for each (Zakon o prekršajima Brčko distrikta BiH čl. 14 st. 1; `no_collision_if_two`).

Which range applies differs between readings 1 and 2; that is a question of interpretation the laws leave, not a conflict. The ranges of the responsible person and the entrepreneur follow the same items.
-/

namespace BihLaw.Findings.Bih3736

/-- What a legal person does to its workers. -/
inductive Hindrance where
  /-- It prevents them from taking part in a strike. -/
  | participation
  /-- It prevents the right to strike in another way, for example the organisation of a strike. -/
  | otherwise
  deriving Repr, DecidableEq

def labourSource (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Zakon o radu Brčko distrikta Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 12/25 (prečišćeni tekst: 34/19, 2/21, 6/21, 15/22)", article }

/-- Čl. 14 st. 1 tač. a (quoted above). Condition: a legal person prevents participation. Allowed: 500 to 5.000 KM. The day of publication was not found; the last day of 2006 is taken. -/
def strikeRange : Norm Hindrance Nat :=
  { source := { jurisdiction := .brcko, rank := .law, act := "Zakon o štrajku",
                gazette := "Službeni glasnik Brčko distrikta BiH 3/06", article := "čl. 14 st. 1 tač. a" }
    enacted := 20061231
    scope := fun h => h = .participation
    deontic := .permission fun _ f => 500 ≤ f ∧ f ≤ 5000 }

/-- Čl. 173 st. 1 tač. ssss (quoted above), wide and without the clause of čl. 1. Compliant: 1.000 to 3.000 KM. -/
def labourRangeNoClause : Norm Hindrance Nat :=
  { source := labourSource "čl. 173 st. 1 tač. ssss"
    enacted := 20200101
    scope := fun _ => True
    deontic := .duty fun _ f => 1000 ≤ f ∧ f ≤ 3000 }

/-- The same with čl. 1: what the special law on strikes fines is taken out. -/
def labourRange : Norm Hindrance Nat :=
  { labourRangeNoClause with
    exceptions := [{ source := labourSource "čl. 1", holds := fun h => h = .participation }] }

/-- Reading 1. -/
theorem not_genuine : ¬ GenuineConflict strikeRange labourRange :=
  fun ⟨_, h⟩ => h.1.2.1.2 _ (List.Mem.head _) h.1.1.1

theorem collide_no_clause : Collide strikeRange labourRangeNoClause .participation :=
  ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl trivial,
   4000, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩

/-- Control: if čl. 1 did not reach the fines, the earlier special item and the later general one would point opposite ways. -/
theorem genuine_if_clause_leaves_out_fines : GenuineConflict strikeRange labourRangeNoClause :=
  ⟨.participation, collide_no_clause,
   unsettled_specialis_posterior
     ⟨rfl, rfl, fun _ _ => trivial, .otherwise, trivial, fun h => Hindrance.noConfusion h⟩
     ⟨rfl, rfl, by decide, by decide, by decide⟩⟩

/-- Reading 2: the labour item covers preventing participation only. -/
def labourRangeSameCases : Norm Hindrance Nat := { labourRangeNoClause with scope := fun h => h = .participation }

theorem settled_if_same_cases : Settled labourRangeSameCases strikeRange :=
  Bih3727.settled_of_later (by decide) rfl ⟨rfl, rfl, by decide, by decide, by decide⟩ (fun ⟨_, _, h, hn⟩ => hn h)
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- A fine fixed for one of two misdemeanours. -/
structure Fixing where
  underLabourLaw : Bool
  amount : Nat
  deriving Repr, DecidableEq

def strikeRangeIfTwo : Norm Hindrance Fixing :=
  { source := strikeRange.source, enacted := strikeRange.enacted, scope := strikeRange.scope
    deontic := .permission fun _ f => f.underLabourLaw = false ∧ 500 ≤ f.amount ∧ f.amount ≤ 5000 }

def labourRangeIfTwo : Norm Hindrance Fixing :=
  { source := labourRangeNoClause.source, enacted := labourRangeNoClause.enacted, scope := labourRangeNoClause.scope
    deontic := .duty fun _ f => f.underLabourLaw = true → 1000 ≤ f.amount ∧ f.amount ≤ 3000 }

/-- Reading 3. -/
theorem no_collision_if_two (h : Hindrance) : ¬ Collide strikeRangeIfTwo labourRangeIfTwo h :=
  fun ⟨_, _, _, h, hn⟩ => hn fun h' => Bool.noConfusion (h.1.symm.trans h')

end BihLaw.Findings.Bih3736
