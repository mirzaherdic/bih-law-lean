import BihLaw.Defeasible

/-!
# BIH-2835 (rejected): a cave in a protected area of category I or II, the permit of the managing body (čl. 46 st. 1) and the permit of the ministry (čl. 232 st. 1), FBiH Zakon o zaštiti prirode

Formalized in MH-2006 from Službene novine Federacije BiH 66/13, 10/25 (amendments applied in corpus/). Candidate `permission_conflict`: whoever has the permit čl. 46 asks for is fined for not asking the ministry for one.

**Nothing collides.** Čl. 46 st. 1 is a requirement, no freedom: 'od organa upravljanja zaštićenim područjem, je potrebno dobiti dozvolu'. It does not say that this permit is enough. Čl. 232 fines whoever 'ne traži dozvolu ministarstva'.
Whoever asks both bodies keeps both (`not_genuine`). The law knows a ministry's permit for the same areas: čl. 159 st. 2, 'Dozvolu za dozvoljene zahvate i radnje u zaštićenim kategorijama Ia, Ib i II daje Federalno ministarstvo'. So the
second permit can be had, and the same act asks for it. If the item only means the permit of čl. 46, which it cites, with the wrong body named, nothing collides either (`no_collision_if_same_permit`).

An inference from the words, no clause. The reading not taken (`genuine_if_enough`): čl. 46 as the full list of what is needed, so that its permit allows the research. Then the scopes are equal and the conflict would be genuine.

What remains is a drafting slip: the item cites čl. 46 for a permit čl. 46 does not name.
-/

namespace BihLaw.Findings.Bih2835

open BihLaw

/-- Someone wants to do something in or at a cave. -/
structure Case where
  /-- čl. 46 st. 1: 'na području prirodnih vrijednosti iz kategorije I. i II.' (čl. 134) -/
  categoryIorII : Bool
  /-- one of the activities čl. 46 st. 1 lists (organised visits, use, research, diving, filming, other interventions); the item of čl. 232 names the same ones and cites čl. 46 -/
  listedActivity : Bool
  /-- čl. 7: averting an immediate danger, or a rescue -/
  danger : Bool
  deriving Repr

/-- Which permits the person asks for and gets before starting. -/
structure Permits where
  managingBody : Bool
  ministry : Bool
  deriving Repr

def zzp (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zaštiti prirode"
    gazette := "Službene novine Federacije BiH 66/13, 10/25", article }

/-- Čl. 7 st. 1: 'Odredbe ovoga Zakona ne primjenjuju se u slučaju odvračanja neposredne opasnosti za život ili zdravlje ljudi ili imovinu, spašavanja ljudi i imovine.' -/
def danger7 : Exception Case := { source := zzp "čl. 7 st. 1", holds := fun s => s.danger = true }

/-- Čl. 46 st. 1: 'U cilju zaštite speleoloških objekata ili njihovih dijelova na području prirodnih vrijednosti iz kategorije I. i II., …, od organa upravljanja zaštićenim područjem, je potrebno dobiti dozvolu za: … obavljanje
naučnih i stručnih istraživanja; …'. -/
def body46 : Norm Case Permits :=
  { source := zzp "čl. 46 st. 1"
    scope := fun s => s.categoryIorII = true ∧ s.listedActivity = true
    exceptions := [danger7]
    deontic := .duty fun _ c => c.managingBody = true }

/-- Čl. 232 st. 1: 'Novčanom kaznom … kaznit će se …, ako: … ne traži dozvolu ministarstva za propisano korištenje, uređenje, istraživanje, ronjenje, snimanje i ostale djelatnosti i zahvate koji utiču na osnovne značajke, uslove i
prirodnu floru i faunu u speleološkom objektu ili njegovom dijelu (čl. 46.)'. The reference gives the cases of čl. 46. -/
def fine232 : Norm Case Permits :=
  { source := zzp "čl. 232 st. 1"
    scope := fun s => s.categoryIorII = true ∧ s.listedActivity = true
    exceptions := [danger7]
    deontic := .duty fun _ c => c.ministry = true }

/-- **Why it is rejected**: whoever gets both permits honours both norms, in every situation. -/
theorem not_genuine : ¬ GenuineConflict body46 fine232 :=
  fun ⟨_, h⟩ => h.1.2.2 { managingBody := true, ministry := true } ⟨rfl, rfl⟩

/-! ## Controls -/

/-- The item read as naming the permit of čl. 46, with the wrong body: it asks for the managing body's permit. -/
def fineSamePermit : Norm Case Permits :=
  { fine232 with deontic := .duty fun _ c => c.managingBody = true }

/-- On that reading even the managing body's permit alone honours both, and čl. 46 read as a full permission does not collide. -/
theorem no_collision_if_same_permit :
    ¬ GenuineConflict { body46 with deontic := .permission fun _ c => c.managingBody = true } fineSamePermit := by
  intro ⟨_, h⟩
  obtain ⟨_, hp, hn⟩ := h.1.2.2
  exact hn hp

/-- The reading not taken: the managing body's permit is enough. -/
def enough46 : Norm Case Permits :=
  { body46 with deontic := .permission fun _ c => c.managingBody = true }

/-- A caving society explores a cave in a national park. -/
def society : Case := { categoryIorII := true, listedActivity := true, danger := false }

theorem no_danger : ∀ e ∈ [danger7], ¬ e.holds society := by
  intro e he
  simp only [List.mem_cons, List.not_mem_nil, or_false] at he
  subst he
  exact Bool.noConfusion

theorem genuine_if_enough : GenuineConflict enough46 fine232 :=
  ⟨society, ⟨⟨⟨rfl, rfl⟩, no_danger⟩, ⟨⟨rfl, rfl⟩, no_danger⟩, { managingBody := true, ministry := false }, rfl, Bool.noConfusion⟩,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Findings.Bih2835
