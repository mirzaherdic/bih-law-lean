import BihLaw.Definitions

/-!
# BIH-3350 (rejected): spontaneous assembly and 'javno okupljanje' in the Bosansko-podrinjski kanton law on public gatherings (čl. 2 with čl. 8 st. 2)

`definition_defect`, failure `unsatisfiable` as recorded (MH-2036), rejected in MH-2367. The act: Službene novine Bosansko-podrinjskog kantona Goražde 11/15.

* Čl. 2 st. 1: 'Јавним окупљањем грађана, у смислу овог Закона, сматра се свако организовано окупљање грађана које се одржава на/у за то прикладном отвореном или затвореном простору.'
* Čl. 2 st. 2: 'Јавна окупљања, у смислу овог Закона, су:' a) peaceful assemblies and public protests, b) public events, c) other forms of gathering.
* Čl. 8 st. 1: a peaceful assembly is an organised gathering to express convictions and interests. St. 2: 'Изузетно од става (1) овог члана, под мирним се окупљањем подразумијева и свако неорганизовано, спонтано окупљање грађана …', in special, sudden situations that matter to the community, for the same
  purpose, in the places set aside.

**The candidate's reading** (`.closed`): st. 1 and st. 2 are two full definitions. Then a spontaneous assembly has no organiser and is no public gathering, and is a peaceful assembly and so is one: no meaning
(`closed_unsatisfiable`).

**Why it is rejected.** The act does not present them so. Čl. 2 is headed 'Појам и врсте јавног окупљања', the concept and the kinds: st. 1 gives the concept and st. 2 divides it (`.division`). A paragraph that divides
the public gatherings into kinds does not say that everything another article counts as a peaceful assembly is a public gathering. Čl. 8 st. 2 adds the spontaneous one as an express exception to st. 1 of that article alone ('Изузетно од става (1) овог члана'), and čl. 9 st. 2 to 4 regulate it as a 'мирно окупљање', not as a public gathering.
The definitions then have a meaning (`division_satisfiable`, the rejection) and only one (`division_determined`).

**The other harmonious reading** (`.kindsDecide`): st. 1 describes the usual case and st. 2 with čl. 8 st. 2 brings spontaneous assemblies in. Some provisions fit it better: the fines of čl. 33 items b and c
speak of a participant of a public gathering where the rule they punish speaks of a peaceful assembly. It also has exactly one meaning (`kindsDecide_satisfiable`, `kindsDecide_determined`). Which of the two holds
decides whether rules written for a public gathering reach a spontaneous one. That is a question of interpretation, not definitions that fail.
-/

namespace BihLaw.Findings.Bih3350

open BihLaw BihLaw.Definitions

def zjo (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .law, act := "Закон о јавном окупљању",
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 11/15", article }

inductive Term where
  | javnoOkupljanje
  | mirnoOkupljanje
  deriving DecidableEq, Repr

/-- A gathering of citizens, with the facts the definitions ask about. -/
structure Gathering where
  /-- 'organizovano' (čl. 2 st. 1, čl. 8 st. 1) -/
  organised : Bool
  /-- held in a suitable place (čl. 2 st. 1, čl. 3) -/
  suitablePlace : Bool
  /-- held to express political, social and other convictions and interests, without violence (čl. 8) -/
  expressesConvictions : Bool
  /-- held in a special, sudden situation that matters to the community, in a place set aside for it (čl. 8 st. 2) -/
  suddenSituation : Bool
  /-- a public event (item b) -/
  publicEvent : Bool
  /-- another form of gathering (item c) -/
  otherForm : Bool
  deriving DecidableEq, Repr

/-- How čl. 2 st. 1 and 2 stand to each other. -/
inductive Reading where
  /-- two full definitions (the candidate's reading) -/
  | closed
  /-- st. 1 defines, st. 2 names the kinds of what st. 1 defines -/
  | division
  /-- st. 2 says what is a public gathering, st. 1 describes the usual one -/
  | kindsDecide
  deriving DecidableEq, Repr

def def21 (r : Reading) : Definition Term Gathering :=
  { term := .javnoOkupljanje, source := zjo "čl. 2 st. 1", scope := "у смислу овог Закона",
    quote := "Јавним окупљањем грађана, у смислу овог Закона, сматра се свако организовано окупљање грађана које се одржава на/у за то прикладном отвореном или затвореном простору.",
    meaning := fun m x => match r with
      | .closed | .division => x.organised && x.suitablePlace
      | .kindsDecide => m .javnoOkupljanje x }

def def22 (r : Reading) : Definition Term Gathering :=
  { term := .javnoOkupljanje, source := zjo "čl. 2 st. 2", scope := "у смислу овог Закона",
    quote := "Јавна окупљања, у смислу овог Закона, су:",
    meaning := fun m x => match r with
      | .closed | .kindsDecide => m .mirnoOkupljanje x || x.publicEvent || x.otherForm
      | .division => m .javnoOkupljanje x }

/-- čl. 8 st. 1 and 2, the one definition of a peaceful assembly: st. 2 adds the unorganised one. -/
def def8 : Definition Term Gathering :=
  { term := .mirnoOkupljanje, source := zjo "čl. 8 st. 1 i 2", scope := "",
    quote := "Под мирним окупљањем и јавним протестом (у даљем тексту: мирно окупљање) подразумијева се свако организовано окупљање грађана … Изузетно од става (1) овог члана, под мирним се окупљањем подразумијева и свако неорганизовано, спонтано окупљање грађана",
    meaning := fun _ x => x.expressesConvictions && (x.organised || x.suddenSituation) }

def gathering (r : Reading) : DefinitionSet Term Gathering :=
  { defs := [def21 r, def22 r, def8],
    defined := by
      intro t
      cases t
      · exact ⟨def21 r, by simp, rfl⟩
      · exact ⟨def8, by simp, rfl⟩
    readings := [
      { words := "Јавна окупљања, у смислу овог Закона, су:", source := zjo "čl. 2 st. 2",
        taken := match r with
          | .closed => "a second full definition"
          | .division => "the kinds of the gatherings st. 1 defines"
          | .kindsDecide => "the definition; st. 1 describes the usual case",
        why := "čl. 2 is headed 'Појам и врсте јавног окупљања': the concept and the kinds. No paragraph says how the two stand to čl. 8 st. 2." }] }

/-- People gather at once after a sudden event, without an organiser, in the place set aside for it. -/
def spontaneous : Gathering :=
  { organised := false, suitablePlace := true, expressesConvictions := true, suddenSituation := true, publicEvent := false, otherForm := false }

/-- Čl. 8 has its own meaning on every reading. -/
def meaning (r : Reading) : Term → Gathering → Bool
  | .mirnoOkupljanje => def8.meaning (fun _ _ => false)
  | .javnoOkupljanje => fun x => match r with
    | .kindsDecide => def8.meaning (fun _ _ => false) x || x.publicEvent || x.otherForm
    | _ => x.organised && x.suitablePlace

/-- **The rejection.** With st. 2 as the division of what st. 1 defines, the definitions have a meaning. -/
theorem division_satisfiable : ¬ DefinitionUnsatisfiable (gathering .division) :=
  not_unsatisfiable_of_satisfied (m := meaning .division) (by
    intro d hd
    simp only [gathering, List.mem_cons, List.not_mem_nil, or_false] at hd
    rcases hd with rfl | rfl | rfl <;> funext x <;> rfl)

theorem kindsDecide_satisfiable : ¬ DefinitionUnsatisfiable (gathering .kindsDecide) :=
  not_unsatisfiable_of_satisfied (m := meaning .kindsDecide) (by
    intro d hd
    simp only [gathering, List.mem_cons, List.not_mem_nil, or_false] at hd
    rcases hd with rfl | rfl | rfl <;> funext x <;> rfl)

/-- … and only one. -/
theorem division_determined : (gathering .division).Determined := by
  apply determined_of
  intro m₁ m₂ h₁ h₂ t
  cases t
  · exact (h₁ (def21 .division) (by simp [gathering])).trans (h₂ (def21 .division) (by simp [gathering])).symm
  · exact (h₁ def8 (by simp [gathering])).trans (h₂ def8 (by simp [gathering])).symm

theorem kindsDecide_determined : (gathering .kindsDecide).Determined := by
  apply determined_of
  intro m₁ m₂ h₁ h₂
  have p : m₁ .mirnoOkupljanje = m₂ .mirnoOkupljanje :=
    (h₁ def8 (by simp [gathering])).trans (h₂ def8 (by simp [gathering])).symm
  intro t
  cases t
  · have j₁ : m₁ .javnoOkupljanje = _ := h₁ (def22 .kindsDecide) (by simp [gathering])
    have j₂ : m₂ .javnoOkupljanje = _ := h₂ (def22 .kindsDecide) (by simp [gathering])
    rw [j₁, j₂]
    funext x
    simp only [def22, p]
  · exact p

/-- What the two readings differ on: the spontaneous assembly. -/
theorem readings_differ : meaning .division .javnoOkupljanje spontaneous = false ∧ meaning .kindsDecide .javnoOkupljanje spontaneous = true := by
  decide

/-- The candidate's reading, not taken: with both paragraphs as full definitions the spontaneous assembly is and is not a public gathering. -/
theorem closed_unsatisfiable : DefinitionUnsatisfiable (gathering .closed) := by
  apply unsatisfiable_of
  intro m hm
  have h₁ : m .javnoOkupljanje spontaneous = false := congrFun (hm (def21 .closed) (by simp [gathering])) spontaneous
  have h₂ : m .javnoOkupljanje spontaneous = (m .mirnoOkupljanje spontaneous || false || false) :=
    congrFun (hm (def22 .closed) (by simp [gathering])) spontaneous
  have h₃ : m .mirnoOkupljanje spontaneous = true := congrFun (hm def8 (by simp [gathering])) spontaneous
  rw [h₁, h₃] at h₂
  exact Bool.noConfusion h₂

end BihLaw.Findings.Bih3350
