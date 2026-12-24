import BihLaw.Defeasible

/-!
# BIH-0668, cross-check (MH-1101)

Independent second formalization, written from the claim and the articles only.

The framework law on higher education reserves the term 'univerzitet' for institutions that, among
other things, run at least five study programmes in at least three of six listed scientific areas;
Tuzlanski kanton lets a university in the field of arts be founded without that condition.
-/

namespace BihLaw.Findings.Bih0668CrossCheck

/-- A higher education institution to be founded and licensed in Tuzlanski kanton. -/
structure Institution where
  /-- 'teološki fakulteti, visoke teološke škole i akademije': outside the framework law (čl. 65)
  and, for the first two, outside the cantonal law (čl. 160 st. 1). -/
  theologicalOrAcademy : Bool
  /-- 'koje se bave i nastavnim i istraživačkim radom' -/
  teachingAndResearch : Bool
  /-- 'koje nude akademske stepene sva tri ciklusa' -/
  allThreeCycles : Bool
  /-- 'sa ciljevima koji uključuju unapređenje znanja, misli i školstva …' (the same in both laws) -/
  statutoryGoals : Bool
  /-- number of different study programmes ('različitih studijskih programa') -/
  programmes : Nat
  /-- how many of the six listed areas (prirodne, tehničke, biomedicina i zdravstvo, biotehničke,
  društvene, humanističke nauke) the programmes come from; arts are not among them -/
  listedAreas : Nat
  /-- 'univerzitet u oblasti umjetnosti' -/
  artsField : Bool
  /-- the founding and licensing conditions other than the definition (cantonal čl. 20, 23, 24, 25) -/
  otherFoundingConditions : Bool

/-- As what the institution is founded. -/
inductive Founding where
  | asUniversity
  | asCollege
  | notFounded
  deriving DecidableEq

/-- Framework law čl. 10 st. 2: "Termin «univerzitet»: - ograničen je na visokoškolske ustanove koje
se bave i nastavnim i istraživačkim radom, koje nude akademske stepene sva tri ciklusa, sa ciljevima
koji uključuju …; - odnosi se na visokoškolsku ustanovu koja realizira najmanje pet različitih
studijskih programa iz najmanje tri naučne oblasti – prirodne nauke, tehničke nauke, biomedicina i
zdravstvo, biotehničke nauke, društvene nauke i humanističke nauke." Both indents are cumulative. -/
def FrameworkUniversity (i : Institution) : Prop :=
  i.teachingAndResearch = true ∧ i.allThreeCycles = true ∧ i.statutoryGoals = true ∧
    5 ≤ i.programmes ∧ 3 ≤ i.listedAreas

/-- Čl. 10 st. 1 and 2: every higher education institution in BiH is a university or a college, and only
one that meets the definition is founded as a university. Čl. 65: "Odredbe ovog zakona ne odnose se na
teološke fakultete, visoke teološke škole i akademije", kept as an exception. Čl. 63 st. 1 binds the
cantons: "kantonalni zakoni iz oblasti visokog obrazovanja uskladit će se s odredbama ovog zakona". No
clause of the law lets a canton widen the term; čl. 63 st. 2 leaves them only what is not regulated. -/
def framework : Norm Institution Founding where
  source :=
    { jurisdiction := .state, rank := .law
      act := "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini"
      gazette := "Službeni glasnik BiH 59/07, 59/09"
      article := "čl. 10 st. 2" }
  scope := fun _ => True
  exceptions :=
    [{ source :=
        { jurisdiction := .state, rank := .law
          act := "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini"
          gazette := "Službeni glasnik BiH 59/07, 59/09"
          article := "čl. 65" }
       holds := fun i => i.theologicalOrAcademy = true }]
  deontic := .duty fun i c => c = .asUniversity → FrameworkUniversity i

/-- Cantonal law čl. 2 st. 1 tač. dd: "Univerzitet je visokoškolska ustanova koja se bavi nastavnim,
naučnim i naučno-istraživačkim radom, koja nudi akademske stepene sva tri ciklusa, sa ciljevima …
i koja realizuje najmanje pet različitih studijskih programa iz najmanje tri naučne oblasti …, osim
univerziteta u oblasti umjetnosti koji se može osnovati ako nudi akademske stepene sva tri ciklusa".
Teaching, research and the goals are required here too, the narrower reading of what 'osim' lifts; the
other founding conditions of the law are required as well. -/
def cantonal : Norm Institution Founding where
  source :=
    { jurisdiction := .canton "Tuzlanski", rank := .law
      act := "Zakon o visokom obrazovanju"
      gazette := "Službene novine Tuzlanskog kantona 21/21 – prečišćeni tekst, 22/21 – autentično tumačenje, 5/22, 11/22, 16/22, 5/25, 14/25"
      article := "čl. 2 st. 1 tač. dd" }
  scope := fun i => i.artsField = true ∧ i.allThreeCycles = true ∧ i.teachingAndResearch = true ∧
    i.statutoryGoals = true ∧ i.otherFoundingConditions = true
  exceptions :=
    [{ source :=
        { jurisdiction := .canton "Tuzlanski", rank := .law
          act := "Zakon o visokom obrazovanju"
          gazette := "Službene novine Tuzlanskog kantona 21/21 – prečišćeni tekst, 22/21 – autentično tumačenje, 5/22, 11/22, 16/22, 5/25, 14/25"
          article := "čl. 160 st. 1" }
       holds := fun i => i.theologicalOrAcademy = true }]
  deontic := .permission fun _ c => c = .asUniversity

/-- A university of arts with three programmes (say music, drama, fine arts), none from a listed area. -/
def artsUniversity : Institution :=
  { theologicalOrAcademy := false, teachingAndResearch := true, allThreeCycles := true
    statutoryGoals := true, programmes := 3, listedAreas := 0, artsField := true
    otherFoundingConditions := true }

/-- Witness: an institution in the field of arts, with teaching and research, all three cycles and the
statutory goals, but three programmes and none from a listed scientific area. The cantonal definition
lets it be founded as a university; under the framework law it may not be one. -/
theorem conflict : GenuineConflict cantonal framework := by
  refine ⟨artsUniversity, ⟨⟨?_, ?_⟩, ⟨trivial, ?_⟩, .asUniversity, rfl, ?_⟩, ?_⟩
  · exact ⟨rfl, rfl, rfl, rfl, rfl⟩
  · intro e he
    simp only [cantonal, List.mem_singleton] at he
    subst he
    simp [artsUniversity]
  · intro e he
    simp only [framework, List.mem_singleton] at he
    subst he
    simp [artsUniversity]
  · intro h
    have hf : FrameworkUniversity artsUniversity := h rfl
    exact absurd hf.2.2.2.1 (by decide)
  · exact unsettled_of_order_ne (by simp [cantonal, framework]) (fun h => h) (fun h => h)

end BihLaw.Findings.Bih0668CrossCheck
