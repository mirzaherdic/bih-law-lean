import BihLaw.Defeasible

/-!
# BIH-4044: guarding a school of Tuzla Canton: only through an agency (decree čl. 7 st. 4, čl. 8 st. 1) vs the choice between an own guard service and an agency (FBiH law čl. 37 st. 1)

Formalized in MH-3543. FBiH law 78/08 with 67/13 (amendments applied in `corpus/`).

FBiH Zakon o agencijama i unutrašnjim službama za zaštitu ljudi i imovine:
* čl. 2 st. 1: 'Poslovi zaštite ljudi i imovine privrednih društava, ustanova i drugih pravnih lica (u daljnjem tekstu: pravna lica) obavljaju se osnivanjem agencija za te poslove ili
  organiziranjem unutrašnje službe zaštite u pravnom licu, u skladu sa ovim Zakonom.' So 'pravna lica' takes in 'ustanove'. A public school is a 'јавна установа' (primary school law čl. 12 st. 2,
  secondary school law čl. 13 st. 4).
* čl. 37 st. 1: 'Pravna lica koja se bave poslovima koji nisu obuhvaćeni čl. 26., 26.a i 26.b ovog zakona mogu organizirati vlastitu unutrašnju zaštitarsku službu za obavljanje poslova
  zaštite svoje imovine, objekata … i lica koja se nalaze u tim objektima i prostora ili angažirati agenciju sklapanjem ugovora.'
* čl. 39 st. 3, 40 st. 1: an own service needs the consent and the approval of the cantonal police authority.
* čl. 26 st. 1 (for legal persons of čl. 26 and those the Government of the canton names under čl. 26a): 'dužna su organizirati vlastitu unutrašnju zaštitarsku službu … ili angažirati agenciju
  sklapanjem ugovora': the same two ways.
* čl. 37 st. 3: 'Organi uprave i upravne organizacije i druge institucije … kantona, grada i općine' have both ways too, 'osim u slučajevima ako je za pojedine organe uprave i upravne
  organizacije posebnim propisom drugačije određeno'. A school is an 'ustanova' (čl. 2 st. 1), so st. 1 governs it.

Decree 15/23 (in force 22. 8. 2023):
* čl. 7 st. 4: 'Škola je dužna provesti odgovarajuće postupke javne nabavke za osiguranje fizičke zaštite i zaključiti okvirni sporazum …'
* čl. 8 st. 1: 'Čuvar-kontrolor ulaza je lice angažovano od strane agencije za zaštitu ljudi i imovine …'
* čl. 7 st. 1: 'škola može sa agencijom … zaključiti ugovor o obavljanju poslova fizičke zaštite'.
* čl. 10: 'Na pitanja koja nisu uređena ovom uredbom primjenjuju se odredbe Zakona o agencijama i unutrašnjim službama …'

**Reading of the decree** (`onlyIfAgency`). Taken: physical protection of a school is done by an agency (`false`): čl. 8 st. 1 says who the guard of a school is, and čl. 7 st. 4 how the school gets
one. It does not matter whether a school may do without any guard (BIH-4043): here it wants one. The other reading: the decree regulates only the school that turns to an agency, and čl. 10 leaves the
rest to the FBiH law. Then nothing collides (`no_collision_if_only_if_agency`). No clause says so.

**The founder's direction** (`founderDirects`). The Canton as founder may direct how its own schools use the choice; čl. 37 st. 1 has no such exception. The witness is a school founded by a
municipality (primary school law čl. 12 st. 2), whose founder is not the Canton, so the result does not need an answer.
-/

namespace BihLaw.Findings.Bih4044

open BihLaw

/-- A school of Tuzla Canton, a legal person, that wants physical protection of a building named in čl. 7 st. 3 of the decree. -/
structure Situation where
  /-- its business is one of čl. 26 or 26b, or the Government of the canton named it under čl. 26a -/
  listed : Bool
  /-- founded by the Canton (alone or with a municipality); if not, by a municipality or city alone -/
  foundedByCanton : Bool
  /-- čl. 37 st. 3: it is an 'organ uprave' or 'upravna organizacija' for which a special regulation provides otherwise -/
  administrationWithSpecialRule : Bool
  /-- the day, as `YYYYMMDD` -/
  date : Nat

structure Conduct where
  /-- guards of the school's own internal service -/
  ownService : Bool
  /-- čl. 39 st. 3, 40 st. 1: the police authority has given its consent and approval -/
  approved : Bool
  /-- guards engaged by an agency under a contract after procurement -/
  agency : Bool

def decree (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .bylaw
    act := "Uredba o osiguranju i provođenju odgovarajuće tehničke i fizičke zaštite u osnovnim i srednjim školama Tuzlanskog kantona"
    gazette := "Službene novine Tuzlanskog kantona 15/23", article }

def agenciesLaw (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o agencijama i unutrašnjim službama za zaštitu ljudi i imovine"
    gazette := "Službene novine Federacije BiH 78/08, 67/13", article }

/-- The two ways of the FBiH law: an own, approved service or an agency. -/
def TwoWays (c : Conduct) : Prop := (c.ownService = true ∧ c.approved = true) ∨ c.agency = true

/-- The Canton's direction to its own schools, as an exception no text of the FBiH law has; used only as a control. -/
def founderException : Exception Situation :=
  { source := decree "čl. 7 st. 4", holds := fun s => s.foundedByCanton = true }

/-- FBiH law čl. 37 st. 1 (quoted above), for legal persons outside čl. 26, 26a and 26b. -/
def choice (founderDirects : Bool) : Norm Situation Conduct :=
  { source := agenciesLaw "čl. 37 st. 1", enacted := 20130907
    scope := fun s => s.listed = false
    exceptions := if founderDirects = true then [founderException] else []
    deontic := .permission fun _ c => TwoWays c }

/-- FBiH law čl. 26 st. 1 (quoted above) for a school on the canton's list: the duty to have protection, in either of the two ways, leaves it the choice between them. -/
def choiceIfListed : Norm Situation Conduct :=
  { source := agenciesLaw "čl. 26 st. 1", enacted := 20130907
    scope := fun s => s.listed = true
    deontic := .permission fun _ c => TwoWays c }

/-- FBiH law čl. 37 st. 3 (quoted above), if a school were an institution of st. 3; its proviso is written as an exception. -/
def choiceOfInstitution : Norm Situation Conduct :=
  { source := agenciesLaw "čl. 37 st. 3", enacted := 20130907
    scope := fun _ => True
    exceptions := [{ source := agenciesLaw "čl. 37 st. 3", holds := fun s => s.administrationWithSpecialRule = true }]
    deontic := .permission fun _ c => TwoWays c }

/-- Decree čl. 7 st. 4 with čl. 8 st. 1 (quoted above): the protection of a school is procured from an agency, and its guards are the agency's. -/
def agencyOnly (onlyIfAgency : Bool) : Norm Situation Conduct :=
  { source := decree "čl. 7 st. 4, čl. 8 st. 1", enacted := 20230822
    scope := fun s => 20230822 ≤ s.date
    deontic := .duty fun _ c => c.agency = true ∨ (onlyIfAgency = true ∧ c.ownService = true) }

/-- A school that wants a guard, today. -/
def school (listed canton : Bool) : Situation :=
  { listed, foundedByCanton := canton, administrationWithSpecialRule := false, date := 20270102 }

/-- It organizes its own approved service and engages no agency. -/
def ownGuards : Conduct := { ownService := true, approved := true, agency := false }

theorem decree_applies (l k b : Bool) : (agencyOnly b).applies (school l k) :=
  Norm.applies_of_no_exceptions rfl (by show 20230822 ≤ 20270102; decide)

theorem forbidden : ¬ (ownGuards.agency = true ∨ (false = true ∧ ownGuards.ownService = true)) := by
  decide

theorem fbih_ne_canton : Jurisdiction.fbih ≠ Jurisdiction.canton "Tuzlanski" := by decide

/-- A school founded by a municipality, on no list of čl. 26a, organizes its own guard service, approved by the police authority, and engages no agency. Čl. 37 st. 1 of the FBiH law allows it;
the decree has the school procure the protection and the guard engaged by an agency. Norms of two legal orders, neither giving way: no rule reconciles them. -/
theorem conflict : GenuineConflict (choice false) (agencyOnly false) :=
  ⟨school false false, ⟨Norm.applies_of_no_exceptions rfl rfl, decree_applies _ _ _, ownGuards, Or.inl ⟨rfl, rfl⟩, forbidden⟩,
    unsettled_of_order_ne fbih_ne_canton (fun h => h) (fun h => h)⟩

/-! ## Controls -/

/-- If the Canton may direct its own schools, the collision stays for the school of a municipality … -/
theorem conflict_if_founder_directs : GenuineConflict (choice true) (agencyOnly false) := by
  refine ⟨school false false, ⟨⟨rfl, ?_⟩, decree_applies _ _ _, ownGuards, Or.inl ⟨rfl, rfl⟩, forbidden⟩,
    unsettled_of_order_ne fbih_ne_canton (fun h => h) (fun h => h)⟩
  intro e he hh
  have : e = founderException := by simpa [choice] using he
  subst this
  exact Bool.noConfusion hh

/-- … and falls away for the Canton's own schools. -/
theorem no_collision_if_founder_directs (b : Bool) (s : Situation) (h : s.foundedByCanton = true) : ¬ Collide (choice true) (agencyOnly b) s :=
  not_collide_of_defeated_left ⟨founderException, by simp [choice], h⟩

/-- A school on the canton's list of čl. 26a has the same two ways under čl. 26 st. 1: the result does not depend on the list. -/
theorem conflict_if_listed : GenuineConflict choiceIfListed (agencyOnly false) :=
  ⟨school true false, ⟨Norm.applies_of_no_exceptions rfl rfl, decree_applies _ _ _, ownGuards, Or.inl ⟨rfl, rfl⟩, forbidden⟩,
    unsettled_of_order_ne fbih_ne_canton (fun h => h) (fun h => h)⟩

/-- If a school were an institution of čl. 37 st. 3 and no organ of administration, the collision stays … -/
theorem conflict_if_institution : GenuineConflict choiceOfInstitution (agencyOnly false) := by
  refine ⟨school false false, ⟨⟨trivial, ?_⟩, decree_applies _ _ _, ownGuards, Or.inl ⟨rfl, rfl⟩, forbidden⟩,
    unsettled_of_order_ne fbih_ne_canton (fun h => h) (fun h => h)⟩
  intro e he hh
  cases he with
  | head => exact Bool.noConfusion hh
  | tail _ h => cases h

/-- … and falls away only if it also were an organ of administration for which the decree is the special regulation. -/
theorem no_collision_if_administration (b : Bool) (s : Situation) (h : s.administrationWithSpecialRule = true) :
    ¬ Collide choiceOfInstitution (agencyOnly b) s :=
  not_collide_of_defeated_left ⟨_, List.Mem.head _, h⟩

/-- If the decree regulates only the school that turns to an agency, nothing collides. -/
theorem no_collision_if_only_if_agency (b : Bool) (s : Situation) : ¬ Collide (choice b) (agencyOnly true) s := by
  intro ⟨_, _, _, hp, hn⟩
  cases hp with
  | inl h => exact hn (Or.inr ⟨rfl, h.1⟩)
  | inr h => exact hn (Or.inl h)

/-- A school can keep both norms by engaging an agency: the clash is with the freedom the FBiH law gives, a `permission_conflict`. -/
theorem both_can_be_kept : ∃ c : Conduct, TwoWays c ∧ c.agency = true :=
  ⟨{ ownService := false, approved := false, agency := true }, Or.inr rfl, rfl⟩

end BihLaw.Findings.Bih4044
