import BihLaw.Defeasible

/-!
# BIH-3385, second formalization (MH-2497)

Written from the claim and the articles alone: the law on public gatherings of the Canton of Sarajevo (32/09; 11/11 does not
change čl. 10 or 18), the Covenant on Civil and Political Rights, the European Convention and the Constitution of BiH.

A foreigner may hold a peaceful gathering, or speak at one, only after asking the police and getting their approval. Anyone
else announces a gathering (čl. 10) and may hold it unless it is banned, and needs nothing at all to speak. The Covenant
secures peaceful assembly to all persons on the territory. The Convention does too, but its čl. 16 leaves the political activity of
aliens to the States, so against the Convention only a non-political gathering is a case. Whether the approval is necessary, and
whether the difference is discrimination, the treaties do not say: open terms, hypotheses of the theorems.
-/

namespace BihLaw.Findings.Bih3385CrossCheck

inductive Role where
  | organise
  | speak
  deriving Repr, DecidableEq

/-- Someone wants to hold a gathering in the canton or speak at one. -/
structure Situation where
  role : Role
  /-- "Strane fizičke i pravne osobe" -/
  foreign : Bool
  /-- a natural person, and not a company or an association -/
  naturalPerson : Bool
  /-- on the territory of BiH and under its jurisdiction (Covenant čl. 2 st. 1) -/
  onTerritory : Bool
  /-- a peaceful gathering (čl. 8 st. 1) -/
  peaceful : Bool
  /-- taking part in it is political activity (Convention čl. 16) -/
  political : Bool
  /-- the gathering is announced to the police in time and in order (čl. 10) -/
  announced : Bool
  /-- BiH has derogated from the freedom in an emergency (Convention čl. 15, Covenant čl. 4) -/
  derogation : Bool
  /-- it is aimed at destroying the rights of others (Convention čl. 17, Covenant čl. 5) -/
  aimedAgainstRights : Bool
  deriving Repr, DecidableEq

/-- What the person does: holds the gathering or speaks, with or without an approval, or stays away. -/
inductive Conduct where
  | actWithoutApproval
  | actAfterApproval
  | refrain
  deriving Repr, DecidableEq

def cantonal (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law, act := "Zakon o javnom okupljanju"
    gazette := "Službene novine Kantona Sarajevo 32/09, 11/11", article }

def convention (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Konvencija za zaštitu ljudskih prava i osnovnih sloboda"
    gazette := "Službeni glasnik BiH 6/99 (text read: Council of Europe / European Court of Human Rights, Bosnian translation)"
    article }

def covenant (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Međunarodni pakt o građanskim i političkim pravima"
    gazette := "Službeni list SFRJ – Međunarodni ugovori 7/71 (text read: UN Mission in Kosovo, Bosnian translation)"
    article }

/-- Is the approval necessary for an aim of Covenant čl. 21 here? -/
def necessary : OpenTerm Situation :=
  { term := "potrebna u jednom demokratskom društvu"
    source := covenant "čl. 21"
    decidedBy := "the court deciding on the misdemeanour or the refusal, the Constitutional Court of BiH"
    why := "the text names the aims but not when a restriction is necessary for them; that is weighed in each case" }

/-- Is asking an approval of foreigners alone a distinction the Covenant forbids? Citizenship is not in its list; it can come
under 'nacionalno … porijeklo' or 'svaku drugu okolnost'. -/
def distinction : OpenTerm Situation :=
  { term := "bez obzira naročito na … nacionalno ili socijalno porijeklo … ili svaku drugu okolnost"
    source := covenant "čl. 2 st. 1"
    decidedBy := "the court deciding on the misdemeanour or the refusal, the Constitutional Court of BiH"
    why := "the text does not name citizenship and does not say when a difference has a sufficient reason" }

/-- The first question under the Convention. The words are the translation's. -/
def conventionNecessary : OpenTerm Situation :=
  { term := "neohodan u demokratskom društvu"
    source := convention "čl. 11 st. 2"
    decidedBy := "the court deciding on the misdemeanour or the refusal, the Constitutional Court of BiH, the European Court of Human Rights"
    why := "the text names the aims but not when a restriction is necessary for them; that is weighed in each case" }

/-- The second question under the Convention. -/
def conventionDiscriminatory : OpenTerm Situation :=
  { term := "bez diskriminacije"
    source := convention "čl. 14"
    decidedBy := "the court deciding on the misdemeanour or the refusal, the Constitutional Court of BiH, the European Court of Human Rights"
    why := "the text does not name citizenship and does not say when a difference has a sufficient reason" }

/-- Čl. 18 st. 1: "Strane fizičke i pravne osobe mogu organizovati mirno okupljanje, odnosno istupati na javnom skupu, samo nakon
podnošenja zahtjeva i izdavanja odobrenja nadležnog policijskog organa." St. 2: the request "podnosi se najkasnije pet dana prije
početka mirnog okupljanja, odnosno istupanja na javnom skupu". St. 3: the grounds of refusal are those of čl. 16. No exception for a
resident, a small gathering or an urgent occasion. Speaking at public events that are not peaceful gatherings (čl. 2 st. 2 b, c) is
left out of the scope. In force since 1. 12. 2009 (čl. 41; published 23. 11. 2009). -/
def approval : Norm Situation Conduct :=
  { source := cantonal "čl. 18 st. 1, 2"
    enacted := 20091201
    scope := fun s => s.foreign = true ∧ s.peaceful = true
    deontic := .duty fun _ c => c ≠ .actWithoutApproval }

/-- Covenant čl. 21: "Priznaje se pravo mirnog okupljanja. Vršenje ovog prava može samo da bude predmet ograničenja nametnutih u
skladu sa zakonom, a koja su potrebna u jednom demokratskom društvu u interesu …". Čl. 2 st. 1: for "svim licima koja se nalaze na
njihovoj teritoriji i koja potpadaju pod njihovu nadležnost … bez obzira naročito na … nacionalno ili socijalno porijeklo, … ili svaku drugu
okolnost". Natural persons only: whether a company has the right is not settled by the text. An organiser is read to have
announced the gathering, as čl. 10 st. 1 asks of everyone, so only the approval is in issue. Exceptions: a restriction that is
necessary and makes no forbidden distinction; čl. 4 (emergency); čl. 5 st. 1 (abuse). -/
def freedom : Norm Situation Conduct :=
  { source := covenant "čl. 21; čl. 2 st. 1"
    scope := fun s => s.naturalPerson = true ∧ s.onTerritory = true ∧ s.peaceful = true ∧ s.announced = true
    exceptions :=
    [ ⟨covenant "čl. 21; čl. 2 st. 1", fun s => necessary.Holds s ∧ ¬ distinction.Holds s⟩,
      ⟨covenant "čl. 4", fun s => s.derogation = true⟩,
      ⟨covenant "čl. 5 st. 1", fun s => s.aimedAgainstRights = true⟩ ]
    deontic := .permission fun _ c => c = .actWithoutApproval ∨ c = .actAfterApproval }

/-- Convention čl. 11 st. 1: "Svako ima pravo na slobodu mirnog okupljanja …"; čl. 14: "bez diskriminacije po bilo kojoj osnovi, kao što
su … nacionalno ili socijalno porijeklo, … ili drugi status". Exceptions: čl. 11 st. 2 with čl. 14; čl. 15; čl. 16: "Nijedna od odredbi iz
članova 10, 11. i 14. neće se tumačiti tako da sprječava visoke strane ugovornice da ograničavaju političku djelatnost stranaca";
čl. 17. Ustav BiH čl. II st. 2: "Ovi akti imaju prioritet nad svim ostalim zakonima" (`outranks`). -/
def conventionFreedom : Norm Situation Conduct :=
  { source := convention "čl. 11 st. 1, 2; čl. 14"
    scope := freedom.scope
    exceptions :=
    [ ⟨convention "čl. 11 st. 2; čl. 14", fun s => conventionNecessary.Holds s ∧ ¬ conventionDiscriminatory.Holds s⟩,
      ⟨convention "čl. 15", fun s => s.derogation = true⟩,
      ⟨convention "čl. 16", fun s => s.foreign = true ∧ s.political = true⟩,
      ⟨convention "čl. 17", fun s => s.aimedAgainstRights = true⟩ ]
    outranks := fun src => src.rank ≠ .constitution
    deontic := freedom.deontic }

/-- A foreigner who lives in Sarajevo wants to say a few words at a duly announced, peaceful gathering of neighbours against
the felling of a row of trees. A citizen may just speak; the foreigner must have asked the police five days before and got their
approval. -/
def witness : Situation :=
  { role := .speak, foreign := true, naturalPerson := true, onTerritory := true, peaceful := true
    political := true, announced := true, derogation := false, aimedAgainstRights := false }

/-- The same foreigner at a gathering that is no political activity: in memory of the victims of a flood. -/
def nonPolitical : Situation := { witness with political := false }

theorem freedom_applies (h : ¬ necessary.Holds witness ∨ distinction.Holds witness) : freedom.applies witness := by
  refine ⟨⟨rfl, rfl, rfl, rfl⟩, ?_⟩
  intro e he
  simp only [freedom, List.mem_cons, List.mem_nil_iff, or_false] at he
  rcases he with rfl | rfl | rfl
  · exact fun ⟨hn, hd⟩ => h.elim (fun h => h hn) (fun h => hd h)
  · intro h; cases h
  · intro h; cases h

theorem conventionFreedom_applies
    (h : ¬ conventionNecessary.Holds nonPolitical ∨ conventionDiscriminatory.Holds nonPolitical) :
    conventionFreedom.applies nonPolitical := by
  refine ⟨⟨rfl, rfl, rfl, rfl⟩, ?_⟩
  intro e he
  simp only [conventionFreedom, List.mem_cons, List.mem_nil_iff, or_false] at he
  rcases he with rfl | rfl | rfl | rfl
  · exact fun ⟨hn, hd⟩ => h.elim (fun h => h hn) (fun h => hd h)
  · intro h; cases h
  · intro h; cases h.2
  · intro h; cases h

/-- **BIH-3385.** If in the witness situation the approval is not necessary in a democratic society, or is a forbidden
distinction, the Covenant lets the foreigner speak without it and the cantonal law forbids that. -/
theorem conflict (h : ¬ necessary.Holds witness ∨ distinction.Holds witness) : GenuineConflict freedom approval :=
  ⟨witness, ⟨freedom_applies h, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
      .actWithoutApproval, Or.inl rfl, fun h => h rfl⟩,
    unsettled_of_order_ne (by intro h; cases h) (fun h => h) (fun h => h)⟩

/-- The same against the Convention, where the gathering is no political activity. -/
theorem conflict_convention
    (h : ¬ conventionNecessary.Holds nonPolitical ∨ conventionDiscriminatory.Holds nonPolitical) :
    GenuineConflict conventionFreedom approval :=
  ⟨nonPolitical, ⟨conventionFreedom_applies h, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
      .actWithoutApproval, Or.inl rfl, fun h => h rfl⟩,
    unsettled_of_order_ne (by intro h; cases h) (fun h => h) (fun h => h)⟩

/-- Control: čl. 16 of the Convention removes the case of a foreigner's political activity from the Convention (not from the
Covenant). -/
theorem no_conflict_convention_if_political (s : Situation) (h : s.political = true) :
    ¬ GenuineConflictAt conventionFreedom approval s := by
  intro hg
  have hf : s.foreign = true := hg.1.2.1.1.1
  exact hg.1.1.2 _ (List.Mem.tail _ (List.Mem.tail _ (List.Mem.head _))) ⟨hf, h⟩

/-- Control: where the approval is necessary and makes no forbidden distinction, nothing collides. -/
theorem no_conflict_if_necessary (s : Situation) (hn : necessary.Holds s) (hd : ¬ distinction.Holds s) :
    ¬ GenuineConflictAt freedom approval s :=
  not_genuine_of_defeated (Or.inl ⟨_, List.Mem.head _, hn, hd⟩)

/-- Control: a citizen needs no approval. -/
theorem no_conflict_for_citizens (s : Situation) (h : s.foreign = false) :
    ¬ GenuineConflictAt freedom approval s := by
  intro hg
  have h' := hg.1.2.1.1.1
  rw [h] at h'; cases h'

end BihLaw.Findings.Bih3385CrossCheck
