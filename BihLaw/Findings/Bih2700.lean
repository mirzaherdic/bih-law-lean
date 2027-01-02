import BihLaw.Defeasible

/-!
# BIH-2700: the degree of the care allowance of a group I invalid wholly unable to care for themselves (FBiH Zakon o pravima branilaca čl. 13 st. 2 tač. 1 vs Pravilnik o dodatku za njegu i pomoć 41/04 čl. 3)

Formalized in MH-3075. The law is the project's consolidation of 33/04 to 6/26 (čl. 13 unchanged since 33/04); the rulebook is the Ministry's copy of 41/04, not a gazette page, and has no amendment in the act lists.

Modelling choices.
* **The case** is a war invalid of group I whose degree is being set.
* **Who still falls under the rulebook**: the Lista invaliditeta (63/21, in force 10. 9. 2021) čl. 1 st. 1 keeps it for those 'koji su svoja prava stekli do dana stupanja na snagu'; for first claims the
  List itself applies (st. 3). That is a condition of the rulebook's norm.
* **Čl. 2 st. 2 of the rulebook** is an exception of čl. 3: the first degree 'mogu' have also invalids with other damages 'pored oštećenja organizma iz člana 3.'. It asks for more than one damage.
* **Ranks**: a law and a bylaw under it (čl. 55 st. 1: 'bliže propise o … dodatku za njegu i pomoć'). Neither yields, so the clash is genuine; the law prevails (`law_prevails`).
* **Readings not taken**: the list of čl. 2 st. 1 as the meaning of 'potpuno nesposobni' (`no_collision_if_list_defines`), and čl. 2 st. 2 stretched to one grave damage (`no_collision_if_exception_reaches_one_damage`).
-/

namespace BihLaw.Findings.Bih2700

open BihLaw

/-- A war invalid of group I (100 %, 'kojima je za redovan život potrebna njega i pomoć od druge osobe', law čl. 10) with a right to the allowance (law čl. 13 st. 1). -/
structure Invalid where
  /-- 'potpuno nesposobni da se brinu o sebi i samostalno obavljaju osnovne životne potrebe' -/
  whollyUnable : Bool
  /-- 'potrebna stalna njega i pomoć drugog lica' -/
  constantCare : Bool
  /-- A damage of the fourteen points of the rulebook čl. 2 st. 1. -/
  listedDamage : Bool
  /-- 'ma koje oštećenje organizma iz Liste procenata vojnog invaliditeta, koje nije obuhvaćeno članom 2. stav 1.' -/
  otherListDamage : Bool
  /-- 'pored oštećenja organizma iz člana 3. … i druga oštećenja organizma' (rulebook čl. 2 st. 2) -/
  furtherDamage : Bool
  /-- The rights were gained before the Lista invaliditeta entered into force (its čl. 1 st. 1). -/
  rightsBeforeList : Bool
  deriving Repr

inductive Degree where
  | first
  | second
  | third
  deriving DecidableEq, Repr

/-- Law čl. 13 st. 2 tač. 1: 'u prvi stepen - ratni vojni invalidi I grupe, koji su potpuno nesposobni da se brinu o sebi i samostalno obavljaju osnovne životne potrebe, a kojima je potrebna stalna njega
i pomoć drugog lica'. The group is in the situation type. -/
def law : Norm Invalid Degree :=
  { source := { jurisdiction := .fbih, rank := .law, act := "Zakon o pravima branilaca i članova njihovih porodica"
                gazette := "Službene novine Federacije BiH 33/04, 56/05, 70/07, 9/10, 90/17, 29/22, 60/24, 6/26"
                article := "čl. 13 st. 2 tač. 1" }
    enacted := 20040620
    scope := fun s => s.whollyUnable = true ∧ s.constantCare = true
    deontic := .duty fun _ d => d = .first }

def rulebookSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o dodatku za njegu i pomoć od strane drugog lica vojnih invalida"
    gazette := "Službene novine Federacije BiH 41/04", article := article }

/-- Rulebook čl. 2 st. 2: 'Izuzetno … u prvi stepen … mogu se razvrstati i vojni invalidi I grupe kod kojih, pored oštećenja organizma iz člana 3. ovog pravilnika postoje i druga oštećenja organizma (…
i dr.), koja vojnog invalida čine nesposobnim za vršenje svih osnovnih životnih potreba i zahtijevaju neprekidnu njegu'. -/
def severalDamages : Exception Invalid :=
  { source := rulebookSource "čl. 2 st. 2"
    holds := fun s => s.otherListDamage = true ∧ s.furtherDamage = true ∧ s.whollyUnable = true ∧ s.constantCare = true }

/-- Rulebook čl. 3: 'U drugi stepen … razvrstavaju se vojni invalidi I grupe kod kojih postoji ma koje oštećenje organizma iz Liste procenata vojnog invaliditeta, koje nije obuhvaćeno članom 2. stav 1.
ovog pravilnika.' Who has a listed damage too is in the first degree by čl. 2 st. 1. In force 1. 8. 2004 (čl. 7). -/
def rulebook : Norm Invalid Degree :=
  { source := rulebookSource "čl. 3"
    enacted := 20040801
    scope := fun s => s.otherListDamage = true ∧ s.listedDamage = false ∧ s.rightsBeforeList = true
    exceptions := [severalDamages]
    deontic := .duty fun _ d => d = .second }

/-- One damage only: a severe organic mental disorder after a head wound (military List point 196 b, up to '100% - I grupa'), so grave that the invalid can do nothing alone. Rights gained before September 2021. -/
def headWound : Invalid :=
  { whollyUnable := true, constantCare := true, listedDamage := false, otherListDamage := true, furtherDamage := false, rightsBeforeList := true }

theorem law_applies : law.applies headWound := Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩

theorem rulebook_applies : rulebook.applies headWound := by
  refine ⟨⟨rfl, rfl, rfl⟩, fun e he => ?_⟩
  cases he with
  | head => exact fun h => Bool.noConfusion h.2.1
  | tail _ h => cases h

/-- The witness in words: a war invalid of group I has one damage, a severe mental disorder after a head wound, and can do nothing without constant care. The law puts such a person into the first degree. The
damage is not among the fourteen of čl. 2 st. 1 and there is no second one, so the rulebook puts the same person into the second. A bylaw against its law: nothing reconciles them. -/
theorem conflict : GenuineConflict law rulebook :=
  ⟨headWound,
    ⟨law_applies, rulebook_applies, fun _ h => Degree.noConfusion (h.1.symm.trans h.2)⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The law is the norm to apply: the first degree. -/
theorem law_prevails : Prevails law rulebook headWound :=
  (superior_beats_posterior (a := law) (b := rulebook) rfl (by decide) (fun h => h) (fun h => h) law_applies rulebook_applies).2

/-! ## Controls -/

/-- With further damages beside it, čl. 2 st. 2 takes the case out of čl. 3. -/
theorem no_collision_with_further_damage (s : Invalid) (h : s.furtherDamage = true) : ¬ Collide law rulebook s :=
  fun hc => hc.2.1.2 severalDamages (List.Mem.head _) ⟨hc.2.1.1.1, h, hc.1.1.1, hc.1.1.2⟩

/-- The reading not taken: the list of čl. 2 st. 1 says who is 'potpuno nesposoban' in the sense of the law. -/
def lawByList : Norm Invalid Degree := { law with scope := fun s => s.listedDamage = true }

theorem no_collision_if_list_defines (s : Invalid) : ¬ Collide lawByList rulebook s := by
  intro hc
  have h1 : s.listedDamage = true := hc.1.1
  have h2 : s.listedDamage = false := hc.2.1.1.2.1
  rw [h1] at h2
  exact Bool.noConfusion h2

/-- The reading not taken: čl. 2 st. 2 also reaches one damage that alone makes the invalid wholly unable. -/
def oneDamageEnough : Exception Invalid :=
  { severalDamages with holds := fun s => s.otherListDamage = true ∧ s.whollyUnable = true ∧ s.constantCare = true }

theorem no_collision_if_exception_reaches_one_damage (s : Invalid) :
    ¬ Collide law { rulebook with exceptions := [oneDamageEnough] } s :=
  fun hc => hc.2.1.2 oneDamageEnough (List.Mem.head _) ⟨hc.2.1.1.1, hc.1.1.1, hc.1.1.2⟩

end BihLaw.Findings.Bih2700
