import BihLaw.Defeasible

/-!
# BIH-4300: business building of 120 m²: free of the fees for allotted land up to 150 m² (čl. 31 st. 2) vs up to 100 m² (čl. 33 st. 1), Unsko-sanski kanton

Law: Zakon o dopunskim pravima branilaca i članova njihovih porodica (Službeni glasnik Unsko-sanskog kantona 31/20, 9/23, 27/23,
15/25, 13/26), consolidated by the project, not an official text. Formalized in MH-3740.

Rejected: the pair is settled. Čl. 31 st. 2 is the rule on one fee, the one for allotted land, on plots up to 500 m²; čl. 33 st. 1 is on that fee
and all those of čl. 32 st. 1, for building and for legalisation. Even read as a limit ('i to'), čl. 33 st. 1 is the wider rule (`settled`). Read as
what it says, a right, it forbids nothing and nothing collides (`no_collision_if_only_right`).

What the text shows: 27/23 wrote both articles at once. In 31/20 čl. 31 already had the 150 m² for business premises and čl. 33 spoke only of the fees
of čl. 32. If the 100 m² also bound the fee of čl. 31, no case above 100 m² would be left for the 150 m² written in the same amending law; the other way
round čl. 33 keeps cases of its own for that fee (legalisation, a dwelling with business premises).

This is an inference, no clause. The other reading, a ban drawn a contrario for buildings above the sizes of čl. 33 alone, is the control
`genuine_if_ban_above_size`. The same holds for the second case of the finding, a dwelling of 200 m² on a plot up to 500 m² (`settled` covers it).
-/

namespace BihLaw.Findings.Bih4300

/-- A provision of the cantonal law on the supplementary rights of veterans. -/
def lawSrc (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law, act := "Zakon o dopunskim pravima branilaca i članova njihovih porodica",
    gazette := "Službeni glasnik Unsko-sanskog kantona 31/20, 9/23, 27/23, 15/25, 13/26", article }

/-- The fee. -/
inductive Fee where
  /-- 'takse i naknade za dodijeljeno zemljište' at the disposal of the canton, city or municipality (čl. 31 st. 1) -/
  | allottedLand
  /-- those of čl. 32 st. 1 -/
  | listedInArt32
  deriving DecidableEq, Repr

inductive Kind where
  | dwelling
  | mixed
  | business
  deriving DecidableEq, Repr

/-- A building of a person of čl. 2 or 3, and the fee asked for it. -/
structure Building where
  fee : Fee
  kind : Kind
  /-- Floor area in m². -/
  area : Nat
  /-- Area of the plot in m². -/
  plot : Nat
  ownNeeds : Bool
  /-- The person has not used the exemption before ('jednom'). -/
  firstUse : Bool
  /-- An existing building is being legalised. -/
  legalisation : Bool
  deriving Repr

/-- What the authority does with the fee. -/
inductive Charge where
  | exempted
  | charged
  deriving DecidableEq, Repr

/-- Čl. 31: "(1) Lice iz člana 2. i člana 3. Zakona oslobađa se jednom od plaćanja taksa i naknada za dodijeljeno zemljište, građevinsko
zemljište površine do 500 m2 …" "(2) Pravo iz stava (1) ovog člana ima lice …, za vlastite potrebe kada gradi stambeni objekat na
građevinskom zemljištu površine do 500 m2, za izgradnju porodične stambene zgrade ili za izgradnju poslovnog prostora površine do 150 m2." -/
def landExemption : Norm Building Charge :=
  { source := lawSrc "čl. 31 st. 1 i 2"
    scope := fun s => s.fee = .allottedLand ∧ s.plot ≤ 500 ∧ s.ownNeeds = true ∧ s.firstUse = true ∧ s.legalisation = false ∧
      (s.kind = .dwelling ∨ s.kind = .business ∧ s.area ≤ 150)
    deontic := .permission fun _ c => c = .exempted }

/-- The sizes of čl. 33 st. 1. -/
def Within (s : Building) : Prop :=
  match s.kind with
  | .dwelling => s.area ≤ 150
  | .mixed => s.area ≤ 250
  | .business => s.area ≤ 100

/-- A first exemption for a building for own needs, whichever the fee. -/
def FirstOwn (s : Building) : Prop := s.ownNeeds = true ∧ s.firstUse = true

/-- Čl. 33 st. 1: "Lice iz člana 2. i 3. Zakona ima pravo jednom na oslobađanja od plaćanja taksa i naknada iz člana 31. i 32. stav (1) prilikom
izgradnje ili legalizacije objekta za vlastite potrebe i to: stambenog objekta površine do 150 m2 ili stambeno-poslovnog objekta površine do
250 m2 ili poslovnog objekta površine do 100 m2." Read, against the outcome, as a limit on every exemption. -/
def sizeLimit : Norm Building Charge :=
  { source := lawSrc "čl. 33 st. 1", scope := FirstOwn, deontic := .duty fun s c => c = .exempted → Within s }

/-- Čl. 31 is the narrower rule and prevails. -/
theorem settled : Settled landExemption sizeLimit :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨h.2.2.1, h.2.2.2.1⟩, ⟨.listedInArt32, .business, 120, 400, true, true, false⟩, ⟨rfl, rfl⟩,
      fun h => absurd h.1 (by decide)⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- So the pair is no genuine conflict in any case. -/
theorem not_genuine : ¬ GenuineConflict landExemption sizeLimit :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inl settled) h

/-! ## Controls -/

/-- Business premises of 120 m² on an allotted plot of 400 m². -/
def witness : Building := ⟨.allottedLand, .business, 120, 400, true, true, false⟩

theorem witness_exempt : landExemption.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, by decide, rfl, rfl, rfl, Or.inr ⟨rfl, by decide⟩⟩

/-- Without the priority rule the two would collide in the case of the finding. -/
theorem literal_collision : Collide landExemption sizeLimit witness :=
  ⟨witness_exempt, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, .exempted, rfl,
    fun h => absurd (show 120 ≤ 100 from h rfl) (by decide)⟩

/-- Čl. 33 st. 1 as the right it gives. -/
def sizeRight : Norm Building Charge :=
  { source := lawSrc "čl. 33 st. 1", scope := fun s => FirstOwn s ∧ Within s, deontic := .permission fun _ c => c = .exempted }

theorem no_collision_if_only_right (s : Building) : ¬ Collide landExemption sizeRight s := fun h => h.2.2

/-- A ban drawn a contrario from čl. 33 st. 1, for larger buildings alone. -/
def banAboveSize : Norm Building Charge :=
  { source := lawSrc "čl. 33 st. 1", scope := fun s => FirstOwn s ∧ ¬ Within s, deontic := .duty fun _ c => c = .charged }

/-- On that reading, not taken, the conditions cross and the conflict would be genuine. -/
theorem genuine_if_ban_above_size : GenuineConflict landExemption banAboveSize :=
  ⟨witness,
    ⟨witness_exempt,
      Norm.applies_of_no_exceptions rfl ⟨⟨rfl, rfl⟩, fun h => absurd (show 120 ≤ 100 from h) (by decide)⟩, .exempted, rfl,
      fun h => by cases h⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := ⟨.allottedLand, .business, 80, 400, true, true, false⟩)
        ⟨rfl, by decide, rfl, rfl, rfl, Or.inr ⟨rfl, by decide⟩⟩ (fun h => h.2 (show 80 ≤ 100 by decide)))
      (not_moreSpecific_of (t := ⟨.listedInArt32, .business, 120, 400, true, true, false⟩)
        ⟨⟨rfl, rfl⟩, fun h => absurd (show 120 ≤ 100 from h) (by decide)⟩ (fun h => absurd h.1 (by decide)))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Findings.Bih4300
