import BihLaw.Defeasible

/-!
# BIH-0768, cross-check (MH-1131)

Second formalization, written from the articles' text without the first module.

Srednjobosanski kanton lets a planning document be amended by a shortened procedure when its basic
concept is not essentially changed; the Federation's law has every amendment go through the procedure
laid down for making and adopting the document, which includes a public debate on the draft.
-/

namespace BihLaw.Findings.Bih0768CrossCheck

/-- The planning documents of FBiH čl. 6 st. 2 that a canton or a municipality adopts; SBK čl. 16 has
them all. (The canton's 'plan parcelacije' is not a planning document of the FBiH law.) -/
inductive Plan where
  | spatial
  | specialArea
  | urban
  | detailed
  deriving DecidableEq

inductive Body where
  | cantonalAssembly
  | municipalCouncil
  deriving DecidableEq

/-- An amendment of a planning document in force in Srednjobosanski kanton. -/
structure Amendment where
  plan : Plan
  body : Body
  /-- 'planski dokument užeg područja': a plan of a wider area stands above it. -/
  narrowerArea : Bool

/-- The procedure followed for the amendment. -/
structure Procedure where
  /-- A draft ('nacrt') is made and adopted for debate. -/
  draftAdopted : Bool
  /-- The draft is put to public debate ('javna rasprava'). -/
  publicDebate : Bool
  /-- The preparer submits the proposal, with text and maps, to the Assembly or council. -/
  proposalSubmitted : Bool
  /-- The Ministry's prior consent that the amendment agrees with the wider area's plan. -/
  ministryConsent : Bool

/-- SBK čl. 43 st. 2: whether an amendment essentially changes the basic concept has no measure in
the law. -/
def conceptKept : OpenTerm Amendment where
  term := "bitno ne mijenja osnovni koncept plana"
  source :=
    { jurisdiction := .canton "Srednjobosanski", rank := .law
      act := "Zakon o prostornom uređenju"
      gazette := "Službene novine Srednjobosanskog kantona 11/14, 1/25"
      article := "čl. 43 st. 2" }
  decidedBy := "nosilac pripreme plana, then the Skupština Kantona or the općinsko vijeće adopting the amendment"
  why := "The law does not define the basic concept of a plan or when a change to it is essential."

/-- SBK Zakon o prostornom uređenju čl. 43 st. 2: "Izuzetno od odredbe stava (1) ovoga člana, izmjena i
dopuna planskoga dokumenta može se obavljati po skraćenom postupku ako se izmjenom i dopunom plana
bitno ne mijenja osnovni koncept plana." St. 3: "Nosilac pripreme plana, u smislu stava (2) ovoga
člana, podnosi Skupštini Kantona, odnosno općinskom vijeću prijedlog izmjene i dopune plana … Ako se
radi o planskom dokumentu užeg područja, nosilac pripreme mora prethodno od Ministarstva pribaviti
saglasnost …". The shortened procedure therefore starts with the proposal: the draft (čl. 40) and the
public debate (čl. 41) of the ordinary procedure, which st. 1 keeps for other amendments, are not
among its steps. -/
def shortened : Norm Amendment Procedure where
  source :=
    { jurisdiction := .canton "Srednjobosanski", rank := .law
      act := "Zakon o prostornom uređenju"
      gazette := "Službene novine Srednjobosanskog kantona 11/14, 1/25"
      article := "čl. 43 st. 2–3" }
  scope := fun s => conceptKept.Holds s
  deontic := .permission fun s c => c.proposalSubmitted = true ∧
    (s.narrowerArea = true → c.ministryConsent = true)

def federalSource : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o prostornom planiranju i korištenju zemljišta na nivou Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 2/06, 72/07, 32/08, 4/10, 13/10, 45/10, 85/21, 92/21, 72/24"
    article := "čl. 23 st. 5, čl. 29 st. 3" }

/-- FBiH Zakon o prostornom planiranju čl. 23 st. 5: "Izmjena planskog dokumenta vrši se po postupku i
na način predviđen za izradu i donošenje tog dokumenta." Čl. 29 st. 3 puts one step into that
procedure for every document: "Nakon usvajanja nacrta svaki dokument prostornog uređenja stavlja se na
javnu raspravu …". Čl. 23 st. 1 names the cantonal legislature and the municipal council, and čl. 6
the documents, so all cases of `Amendment` are covered. No exception for small amendments. -/
def fullProcedure : Norm Amendment Procedure where
  source := federalSource
  enacted := 20060126
  scope := fun _ => True
  deontic := .duty fun _ c => c.proposalSubmitted = true → c.draftAdopted = true ∧ c.publicDebate = true

/-- An urban plan of a municipal seat, adopted by the municipal council, narrower than the municipal
and cantonal spatial plans. -/
def witness : Amendment := ⟨.urban, .municipalCouncil, true⟩

/-- The proposal goes to the council with the Ministry's consent, without draft or debate. -/
def straightToCouncil : Procedure := ⟨false, false, true, true⟩

/-- A municipal council amends the urban plan of the municipal seat, and the amendment does not
essentially change its basic concept. The canton's law lets the preparer take the proposal, with the
Ministry's consent, straight to the council; the Federation's law requires the procedure for making the
plan, with a draft and its public debate. **If** the change is found not essential, the two collide;
they are of two legal orders and neither yields. -/
theorem conflict (h : Determined [conceptKept] witness) : GenuineConflict shortened fullProcedure := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl (h _ (List.mem_singleton.2 rfl)),
    Norm.applies_of_no_exceptions rfl trivial, straightToCouncil, ⟨rfl, fun _ => rfl⟩, ?_⟩,
    unsettled_of_order_ne (by decide) id id⟩
  intro hc
  exact absurd (hc rfl).1 (by decide)

/-! ## The delegations to the canton

FBiH čl. 29 st. 2: "Postupak donošenja planskog dokumenta iz nadležnosti kantona utvrdit će kanton svojim
propisom." Čl. 16 st. 4: "… ostala pitanja vezana za donošenje Prostornog plana općine uredit će se
kantonalnim zakonom o prostornom uređenju." Read within the law, they let the canton fill in the
procedure but not drop what čl. 23 st. 5 and čl. 29 st. 3 ('svaki dokument') require. Even on the widest
reading, that they free the canton from both, the conflict stays for the documents they do not name:
the urban and detailed plans a municipal council adopts. -/

/-- The duty with both delegations read as exceptions. -/
def fullProcedureNarrow : Norm Amendment Procedure :=
  { fullProcedure with
    exceptions :=
      [ { source := { federalSource with article := "čl. 29 st. 2" }
          holds := fun s => s.body = .cantonalAssembly },
        { source := { federalSource with article := "čl. 16 st. 4" }
          holds := fun s => s.plan = .spatial ∧ s.body = .municipalCouncil } ] }

theorem conflict_narrow (h : Determined [conceptKept] witness) :
    GenuineConflict shortened fullProcedureNarrow := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl (h _ (List.mem_singleton.2 rfl)),
    ⟨trivial, ?_⟩, straightToCouncil, ⟨rfl, fun _ => rfl⟩, ?_⟩,
    unsettled_of_order_ne (by decide) id id⟩
  · intro e he
    simp only [fullProcedureNarrow, List.mem_cons, List.not_mem_nil, or_false] at he
    rcases he with rfl | rfl
    · intro hx; exact absurd hx (by decide)
    · intro hx; exact absurd hx.1 (by decide)
  · intro hc
    exact absurd (hc rfl).1 (by decide)

end BihLaw.Findings.Bih0768CrossCheck
