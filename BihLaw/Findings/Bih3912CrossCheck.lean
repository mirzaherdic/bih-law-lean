import BihLaw.Defeasible

/-!
# BIH-3912, blind cross-check (MH-2607)

Independent second formalization, from the claim and the corpus text only. A supplier of a company registered in Republika Srpska asks for an
extract from the main book of the register. The state framework law gives everyone the extract without proof of a legal interest; the RS law
has it issued at the request of the company's representative, a member of its governing body or a competent authority.
-/

namespace BihLaw.Findings.Bih3912CrossCheck

/-- The state framework law, at the article given. -/
def framework (article : String) : Source :=
  { jurisdiction := .state, rank := .law
    act := "Okvirni zakon o registraciji poslovnih subjekata u Bosni i Hercegovini"
    gazette := "Službeni glasnik BiH 42/04"
    article }

/-- The RS registration law, at the article given. -/
def rsLaw (article : String) : Source :=
  { jurisdiction := .rs, rank := .law
    act := "Zakon o registraciji poslovnih subjekata u Republici Srpskoj"
    gazette := "Službeni glasnik Republike Srpske 67/13, 15/16, 84/19, 1/26"
    article }

/-- One request to a registration court about one registered subject. -/
structure Situation where
  /-- the subject is in the main book of the RS register (RS čl. 2 tač. a, đ) -/
  inRsRegister : Bool
  /-- state čl. 3 tač. f: a company, cooperative or other legal person founded for profit -/
  businessForProfit : Bool
  /-- RS čl. 2 tač. t, čl. 86 st. 1: 'lice ovlašćeno za zastupanje subjekta upisa' -/
  representative : Bool
  /-- 'član organa upravljanja' -/
  governingMember : Bool
  /-- 'nadležni (državni) organ' -/
  authority : Bool
  /-- the person has a legal interest and shows it -/
  provesInterest : Bool

/-- What the court gives the person who asked. -/
inductive Conduct where
  /-- the extract: the current or all data of the main book on the subject -/
  | extract
  /-- a certificate of single data (RS čl. 2 tač. ć, u; čl. 86 st. 1, second sentence) -/
  | certificate
  | nothing
  deriving DecidableEq

/-- State čl. 4 st. 1 tač. h ('javnosti - svako može, bez dokazivanja pravnog interesa, razgledati podatke upisane u Glavnoj knjizi Registra …, te
zahtijevati da mu se izda izvod') with st. 2 ('Ostvarenje prava uvida u podatke Glavne knjige Registra, koja se vodi u elektronskom obliku, te
davanje izvoda iz nje, dužan je omogućiti svaki registarski sud'). The words after 'izvod' in tač. h speak of the collection of documents; st. 2
names the extract from the main book itself. No condition on the person. -/
def everyone : Norm Situation Conduct where
  source := framework "čl. 4 st. 1 tač. h, čl. 4 st. 2"
  enacted := 20040918
  scope s := s.businessForProfit = true
  deontic := .permission fun _ c => c = .extract

/-- One of the persons RS čl. 86 st. 1 lists. -/
def Listed (s : Situation) : Prop :=
  s.representative = true ∨ s.governingMember = true ∨ s.authority = true

/-- RS čl. 2 tač. t: 'izvod iz Registra je javna isprava …, koja se izdaje na zahtjev lica ovlašćenog za zastupanje subjekta upisa, odnosno člana organa
upravljanja subjekta upisa, odnosno nadležnog organa'. Čl. 86 st. 1: the court 'na zahtjev lica ovlašćenog za zastupanje subjekta upisa odnosno
člana organa upravljanja poslovnog subjekta odnosno nadležnog državnog organa, dužan je izdati izvod', while the certificate goes to
'zainteresovano lice'. The list is read as closed: it stands in the definition, and the same paragraph has another document for others. -/
def listedOnly : Norm Situation Conduct where
  source := rsLaw "čl. 2 tač. t, čl. 86 st. 1"
  scope s := s.inRsRegister = true
  deontic := .duty fun s c => c = .extract → Listed s

/-- A supplier of a company in Banja Luka, who even proves a legal interest. -/
def witness : Situation :=
  { inRsRegister := true, businessForProfit := true, representative := false, governingMember := false, authority := false,
    provesInterest := true }

/-- **The conflict.** The supplier is 'svako', so the state law lets them have the extract; they are none of the persons the RS law lists, so the
court may not issue it to them. The witness proves an interest, so the result does not depend on whether 'zainteresirano lice' in state
čl. 3 tač. l asks for one. The laws are of different legal orders and neither gives way by a clause. -/
theorem conflict : GenuineConflict everyone listedOnly := by
  refine ⟨witness, ⟨⟨by simp [everyone, witness], by simp [everyone]⟩,
    ⟨by simp [listedOnly, witness], by simp [listedOnly]⟩, .extract, rfl, ?_⟩, ?_⟩
  · intro h
    exact absurd (h rfl) (by simp [Listed, witness])
  · exact unsettled_of_order_ne (by simp [everyone, listedOnly, framework, rsLaw]) (fun h => h) (fun h => h)

/-! ## Controls -/

/-- The state norm if 'zainteresirano lice' (čl. 3 tač. l) asked for a proven interest. -/
def interested : Norm Situation Conduct :=
  { everyone with scope := fun s => everyone.scope s ∧ s.provesInterest = true }

/-- The conflict stands on that reading too. -/
theorem conflict_if_interest_needed : GenuineConflict interested listedOnly := by
  refine ⟨witness, ⟨⟨by simp [interested, everyone, witness], by simp [interested, everyone]⟩,
    ⟨by simp [listedOnly, witness], by simp [listedOnly]⟩, .extract, rfl, ?_⟩, ?_⟩
  · intro h
    exact absurd (h rfl) (by simp [Listed, witness])
  · exact unsettled_of_order_ne (by simp [interested, everyone, listedOnly, framework, rsLaw]) (fun h => h) (fun h => h)

/-- The RS norm if it only said to whom the court must issue the extract, and left others open. -/
def mustForListed : Norm Situation Conduct where
  source := rsLaw "čl. 86 st. 1"
  scope s := s.inRsRegister = true ∧ Listed s
  deontic := .duty fun _ c => c = .extract

/-- Then nothing would collide. Not the reading taken: see `listedOnly`. -/
theorem no_collision_if_list_open (s : Situation) : ¬ Collide everyone mustForListed s := by
  intro ⟨_, _, c, h, h'⟩
  exact h' h

/-- No collision for the persons the RS law lists. -/
theorem no_collision_for_listed (s : Situation) (hl : Listed s) : ¬ Collide everyone listedOnly s := by
  intro ⟨_, _, _, _, h'⟩
  exact h' fun _ => hl

end BihLaw.Findings.Bih3912CrossCheck
