import BihLaw.Defeasible

/-!
# BIH-4014: who sets the content of the statement on leaving office: the Office (Una-Sana law čl. 17 st. 1) vs the cantonal Government on the Office's proposal (decree on the Register čl. 8 st. 4)

Formalized in MH-3535.

* Law (17/22, 10/23, 20/24) čl. 17 st. 1, as written by 20/24 (in force 3 August 2024): 'Izgled i sadržaj obrasca prijave iz člana 16. i obrasca iz člana 11. stav (2) propisuje Ured.'
* Law čl. 11 st. 2: whoever leaves, 'nosilac javne funkcije i rukovodeći državni službenik dužan je dati izjavu da nisu pokrenute nikakve aktivnosti sticanja imovine …'. It is the only paper in that paragraph, so 'obrazac iz člana
  11. stav (2)' is the form of this statement.
* Decree (20/22, 15/24) čl. 8 st. 3: 'Nosilac javne funkcije je, u skladu sa članom 11. stav (2) Zakona, dužan dostaviti Uredu i izjavu …'; st. 4: 'Vlada Unsko-sanskog kantona će na prijedlog Ureda, definisati sadržaj izjave iz
  stava (3) ovog člana.'

The decree names čl. 11 st. 2 of the law itself, so both speak of one statement, and each gives its content to another body (as BIH-1194). If the 'sadržaj obrasca' and the 'sadržaj izjave' were two things, nothing would collide
(`no_collision_two_contents`); the law gives the Office the content, not only the look ('izgled i sadržaj'), and the content of a form for a statement is what is stated.
-/

namespace BihLaw.Findings.Bih4014

/-- Who leaves. Law čl. 11 st. 2 names both; decree čl. 8 st. 3 only the office-holder. -/
inductive Leaver where
  /-- 'nosilac javne funkcije' -/
  | officeHolder
  /-- 'rukovodeći državni službenik' -/
  | managingCivilServant
  deriving Repr, DecidableEq

inductive Body where
  /-- 'Ured' za borbu protiv korupcije -/
  | office
  /-- 'Vlada Unsko-sanskog kantona' -/
  | government
  deriving Repr, DecidableEq

/-- What the two paragraphs speak of. -/
inductive Reading where
  /-- one content: that of the statement on its form (taken) -/
  | oneContent
  /-- the content of the form and the content of the statement are two things -/
  | twoContents
  deriving Repr, DecidableEq

/-- Conduct: who sets each. -/
structure Setting where
  /-- who sets the 'sadržaj obrasca' -/
  form : Body
  /-- who sets the 'sadržaj izjave' -/
  statement : Body
  /-- the Office made the proposal -/
  proposedByOffice : Bool
  deriving Repr, DecidableEq

def lawSource : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law,
    act := "Zakon o prijavljivanju i postupku provjere podataka o imovini nosioca javnih funkcija u Unsko-sanskom kantonu",
    gazette := "Službeni glasnik Unsko-sanskog kantona 17/22 – prečišćeni tekst, 10/23, 20/24", article := "čl. 17 st. 1" }

def decreeSource : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .bylaw,
    act := "Uredba o uspostavljanju i vođenju Registra ličnih podataka o imovini i postupku provjere imovine nosioca javnih funkcija u Unsko-sanskom kantonu",
    gazette := "Službeni glasnik Unsko-sanskog kantona 20/22, 15/24", article := "čl. 8 st. 4" }

/-- Law čl. 17 st. 1 with čl. 11 st. 2, quoted above. It covers the statement of everyone who leaves. Compliant: the Office sets the content. -/
def officePrescribes (r : Reading) : Norm Leaver Setting :=
  { source := lawSource
    enacted := 20240803
    scope := fun _ => True
    deontic := .duty fun _ c => c.form = .office ∧ (r = .oneContent → c.statement = .office) }

/-- Decree čl. 8 st. 4 with st. 3, quoted above. Condition: an office-holder leaves. Compliant: the Government sets the content, on the Office's proposal. -/
def governmentDefines (r : Reading) : Norm Leaver Setting :=
  { source := decreeSource
    enacted := 20220623
    scope := fun s => s = .officeHolder
    deontic := .duty fun _ c => c.statement = .government ∧ c.proposedByOffice = true ∧ (r = .oneContent → c.form = .government) }

/-- An office-holder leaves office and owes the statement. The law has the Office set its content, the decree the Government. A law and a bylaw, neither yields: the decree is unlawful where it collides. -/
theorem conflict : GenuineConflict (officePrescribes .oneContent) (governmentDefines .oneContent) := by
  refine ⟨.officeHolder, ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl rfl, ?_⟩,
    unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩
  intro c ⟨h1, h2⟩
  exact Body.noConfusion ((h1.2 rfl).symm.trans h2.1)

/-- The law is the norm to apply. -/
theorem law_prevails : PrevailsBy .superior (officePrescribes .oneContent) (governmentDefines .oneContent) :=
  ⟨Or.inl ⟨rfl, by decide⟩, fun h => h⟩

/-! ## Controls -/

/-- If the form and the statement had two contents, each body could set its own. -/
theorem no_collision_two_contents (s : Leaver) : ¬ Collide (officePrescribes .twoContents) (governmentDefines .twoContents) s :=
  fun h => h.2.2 ⟨.office, .government, true⟩ ⟨⟨rfl, fun e => Reading.noConfusion e⟩, rfl, rfl, fun e => Reading.noConfusion e⟩

/-- The decree says nothing on the statement of a managing civil servant. -/
theorem no_collision_civil_servant (r : Reading) : ¬ Collide (officePrescribes r) (governmentDefines r) .managingCivilServant :=
  fun h => Leaver.noConfusion h.2.1.1

/-- For the person who gives the statement: with one text from both bodies, both are honoured. The clash is over who decides. -/
theorem no_clash_for_the_giver (officeText governmentText : Nat) (h : officeText = governmentText) :
    ∃ used, used = officeText ∧ used = governmentText :=
  ⟨officeText, rfl, h⟩

end BihLaw.Findings.Bih4014
