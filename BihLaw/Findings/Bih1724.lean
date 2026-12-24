import BihLaw.Defeasible

/-!
# BIH-1724: research institutes in Tuzlanski kanton: no library among the law's conditions (law čl. 39) vs entry in the Register only with scientific documentation or a library (rulebook čl. 3 st. 2 tač. f)

Formalized in MH-1268. Acts: Zakon o naučnoistraživačkom radu (Službene novine Tuzlanskog kantona 14/17, 8/21, 16/22, 9/23, 3/24, 2/25,
18/25; "the law") and Pravilnik o uslovima i postupku upisa naučnoistraživačkih organizacija u Registar naučnoistraživačkih
organizacija (15/18, 18/22; "the rulebook"), the minister's bylaw under čl. 59 st. 4 of the law.

**Witness.** An institute of chemistry that meets čl. 39 st. 1 a) to e) of the law, with four researchers employed full time, and has
neither scientific documentation nor a library and information centre. The law lets it do research in the general interest; the
rulebook refuses its entry, and without entry it may not.

**Entry and work.** Law čl. 59 st. 1: 'Ministarstvo vodi Registar, a u Registar se upisuju samo organizacije koje ispunjavaju uslove
za obavljanje naučnoistraživačkog rada, u skladu sa ovim zakonom.' St. 2: 'Naučnoistraživačke organizacije koje nisu upisane ili su
izbrisane iz Registra ne mogu učestvovati u ostvarivanju programa iz člana 16. ovog zakona.' The law therefore allows an
organisation that meets its conditions to do the work **as an entered organisation**, and the conditions of entry are those of the
law. The conduct records both facts, entry and work; work without entry is not allowed by the law either (`only_through_entry`).

**The power of the minister.** Čl. 59 st. 4: 'Propisom koji donosi ministar bliže se uređuju uslovi i postupak upisa …'. 'Bliže'
lets the minister detail the law's conditions; the law contains no clause giving way to the bylaw, so `yields` stays empty. The law
is the higher norm (`law_prevails`), which does not settle the collision.

**Is the documentation part of the 'means' of čl. 39 e)?** Čl. 39 st. 1 e) asks for 'prostor, opremu i druga potrebna sredstva za
ostvarivanje programa i projekta'. Čl. 41 st. 1 asks a development institute for the same in item d) and, beside it, in item e) for
'naučno-informativnu dokumentaciju ili bibliotečko-informacioni centar'. The law thus counts the two as different conditions and
sets the second for development institutes only; the rulebook also lists them apart (items e and f). So the documentation is no
detail ('bliže') of čl. 39 e) but a further condition. Whether the means suffice for the programme stays an open term.
Were the documentation always among those means, nothing would collide (`no_collision_if_means_include_it`).

**Who item f) is for.** The lead-in of čl. 3 st. 2 names every 'naučnoistraživačka organizacija'. Item d) is marked '(za
naučnoistraživačke institute)'; item f) has no mark for development institutes, and čl. 5 st. 6 has the commission check it on the spot at
the organisation that applied, whatever its kind. Read as meant for development institutes only, it would not collide
(`no_collision_if_development_only`).
-/

namespace BihLaw.Findings.Bih1724

/-- Research organisations of law čl. 34, as far as the two rules tell them apart, and any other organisation. -/
inductive Kind where
  | university
  /-- naučnoistraživački institut, also in a higher education institution (čl. 34 tač. b, d) -/
  | researchInstitute
  /-- istraživačkorazvojni institut, also in a higher education institution (čl. 34 tač. c, e) -/
  | developmentInstitute
  /-- istraživački centar (čl. 34 tač. f) -/
  | researchCentre
  /-- naučno udruženje (čl. 34 tač. g) -/
  | association
  /-- centar izuzetnih vrijednosti (čl. 34 tač. h) -/
  | centreOfExcellence
  /-- not a research organisation -/
  | other
  deriving Repr, DecidableEq

/-- An organisation that applies for entry in the Register, with the facts the two rules ask for. -/
structure Organisation where
  kind : Kind
  /-- its field is the social sciences or the humanities -/
  socialSciencesOrHumanities : Bool
  /-- it has a programme of research -/
  programme : Bool
  /-- researchers it employs full time -/
  fullTime : Nat
  /-- of them, in a scientific title (naučno zvanje) -/
  scientificTitle : Nat
  /-- of them, counted as istraživač saradnik or higher -/
  associateOrHigher : Nat
  /-- it has a programme for developing young researchers -/
  youngResearchersProgramme : Bool
  /-- it has scientific documentation or a library and information centre -/
  documentationOrLibrary : Bool
  deriving Repr

/-- What the organisation does. -/
structure Conduct where
  /-- it is entered in the Register on its application -/
  entered : Bool
  /-- it does research in the general interest, within the programmes of law čl. 16 -/
  generalInterestWork : Bool
  deriving Repr, DecidableEq

def lawSource (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law, act := "Zakon o naučnoistraživačkom radu",
    gazette := "Službene novine Tuzlanskog kantona 14/17, 8/21, 16/22, 9/23, 3/24, 2/25, 18/25", article }

def rulebookSource (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .bylaw,
    act := "Pravilnik o uslovima i postupku upisa naučnoistraživačkih organizacija u Registar naučnoistraživačkih organizacija",
    gazette := "Službene novine Tuzlanskog kantona 15/18, 18/22", article }

/-- čl. 39 st. 1 tač. b: 'rezultatima naučnoistraživačkog rada doprinosi razvoju nauke'. -/
def results : OpenTerm Organisation :=
  { term := "rezultatima naučnoistraživačkog rada doprinosi razvoju nauke"
    source := lawSource "čl. 39 st. 1 tač. b"
    decidedBy := "the Ministry of Education and Science of Tuzlanski kanton, after the opinion of the Cantonal Council"
    why := "a judgment of scientific value; the law gives no measure" }

/-- čl. 39 st. 1 tač. c: 'kompetentna za oblast nauke kojom se institut bavi'. -/
def competent : OpenTerm Organisation :=
  { term := "kompetentna za oblast nauke kojom se institut bavi"
    source := lawSource "čl. 39 st. 1 tač. c"
    decidedBy := "the Ministry of Education and Science of Tuzlanski kanton, after the opinion of the Cantonal Council"
    why := "the law gives no measure of competence beyond the titles it counts separately" }

/-- čl. 39 st. 1 tač. e: 'prostor, opremu i druga potrebna sredstva za ostvarivanje programa i projekta'. -/
def means : OpenTerm Organisation :=
  { term := "prostor, opremu i druga potrebna sredstva za ostvarivanje programa i projekta"
    source := lawSource "čl. 39 st. 1 tač. e"
    decidedBy := "the Ministry of Education and Science of Tuzlanski kanton, after the opinion of the Cantonal Council"
    why := "what is needed depends on the institute's programme; the law names no list" }

/-- Law čl. 39 st. 1: 'Naučnoistraživački institut može obavljati naučnoistraživački rad radi ostvarenja općeg interesa iz člana 16. ovog
zakona, ako: a) ima program naučnoistraživačkog rada, b) rezultatima naučnoistraživačkog rada doprinosi razvoju nauke, c) ima u radnom
odnosu sa punim radnim vremenom najmanje četiri naučna radnika kompetentna …, od kojih dva istraživača u naučnom zvanju i dva
istraživača u zvanju istraživač saradnik ili višem zvanju, d) ima program razvoja naučnoistraživačkog podmlatka i e) ima prostor,
opremu i druga potrebna sredstva …'. All five are encoded. Allowed: the work, as an entered organisation (čl. 59 st. 1 and 2). -/
def instituteMayWork : Norm Organisation Conduct :=
  { source := lawSource "čl. 39 st. 1"
    enacted := 20171017
    scope := fun s => s.kind = .researchInstitute ∧ s.programme = true ∧ results.Holds s ∧
      (4 ≤ s.fullTime ∧ 2 ≤ s.scientificTitle ∧ 2 ≤ s.associateOrHigher) ∧ competent.Holds s ∧
      s.youngResearchersProgramme = true ∧ means.Holds s
    deontic := .permission fun _ c => c.generalInterestWork = true → c.entered = true }

/-- Rulebook čl. 3 st. 3: 'Naučnoistraživački institut u oblasti društvenih i humanističkih nauka pored uslova utvrđenih u stavu (1) i
stavu (2) tačke a), b), d) i e) ovog člana, prilikom upisa u Registar mora da ima … najmanje dva naučna radnika …'. For these
institutes items c) and f) of st. 2 do not apply. -/
def socialSciences : Exception Organisation :=
  { source := rulebookSource "čl. 3 st. 3"
    holds := fun s => s.kind = .researchInstitute ∧ s.socialSciencesOrHumanities = true }

/-- Rulebook čl. 3 st. 2 tač. f: '… naučnoistraživačka organizacija prilikom upisa u Registar mora da ima: … f) naučno-informativnu
dokumentaciju ili bibliotečko-informativni centar'. Condition encoded: the applicant is a research organisation (law čl. 34).
Compliant: it is entered only with one of the two. Exception: st. 3. -/
def documentationForEntry : Norm Organisation Conduct :=
  { source := rulebookSource "čl. 3 st. 2 tač. f"
    enacted := 20181019
    scope := fun s => s.kind ≠ .other
    exceptions := [socialSciences]
    deontic := .duty fun s c => c.entered = true → s.documentationOrLibrary = true }

/-- An institute of chemistry with everything čl. 39 st. 1 names and neither documentation nor a library. -/
def witness : Organisation :=
  { kind := .researchInstitute, socialSciencesOrHumanities := false, programme := true
    fullTime := 4, scientificTitle := 2, associateOrHigher := 2
    youngResearchersProgramme := true, documentationOrLibrary := false }

/-- The institute meets every condition of čl. 39 st. 1, once the Ministry finds so for its results, staff and means, and is a research
organisation outside st. 3 without the documentation of item f): the law allows entry and work, the rulebook forbids the entry. -/
theorem collision (h : Determined [results, competent, means] witness) : Collide instituteMayWork documentationForEntry witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, h _ (by simp), by decide, h _ (by simp), rfl, h _ (by simp)⟩, ⟨fun hk => Kind.noConfusion hk, ?_⟩,
    ⟨true, true⟩, fun _ => rfl, fun hn => absurd (hn rfl) (by decide)⟩
  intro e he hs
  cases List.mem_singleton.1 he
  exact absurd hs.2 (by decide)

/-- Law against bylaw, neither yielding: no reconciling rule decides. -/
theorem unsettled : ¬ Settled instituteMayWork documentationForEntry ∧ ¬ Settled documentationForEntry instituteMayWork :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- The conflict. The institute meets every condition of čl. 39 st. 1, once the Ministry finds so for its results, staff and means, and is a research
organisation outside st. 3 without the documentation of item f): the law allows entry and work, the rulebook forbids the entry. -/
theorem conflict (h : Determined [results, competent, means] witness) : GenuineConflict instituteMayWork documentationForEntry :=
  ⟨witness, collision h, unsettled⟩

/-- The law is the norm to apply (*lex superior*): the rulebook's condition is unlawful where it refuses the witness. -/
theorem law_prevails (h : Determined [results, competent, means] witness) : Prevails instituteMayWork documentationForEntry witness :=
  (superior_beats_posterior (a := instituteMayWork) (b := documentationForEntry) rfl (by decide) (fun h => h) (fun h => h) (collision h).1 (collision h).2.1).2

/-- The law allows the work only to an entered organisation (čl. 59 st. 2), so staying out of the Register is no way to use the
permission: whoever does the work as the law allows is entered. -/
theorem only_through_entry {s : Organisation} {c : Conduct} (hw : c.generalInterestWork = true)
    (ha : c.generalInterestWork = true → c.entered = true) (hr : c.entered = true → s.documentationOrLibrary = true) : s.documentationOrLibrary = true :=
  hr (ha hw)

/-- The reading **not** taken of čl. 39 e): sufficient means always include the documentation or a library. -/
theorem no_collision_if_means_include_it (hm : ∀ s, means.Holds s → s.documentationOrLibrary = true) (s : Organisation) :
    ¬ Collide instituteMayWork documentationForEntry s :=
  fun ⟨hp, _, _, _, hn⟩ => hn fun _ => hm s hp.1.2.2.2.2.2.2

/-- The reading **not** taken of item f): for development institutes only. -/
def documentationForDevelopmentOnly : Norm Organisation Conduct :=
  { documentationForEntry with scope := fun s => s.kind = .developmentInstitute }

theorem no_collision_if_development_only (s : Organisation) :
    ¬ Collide instituteMayWork documentationForDevelopmentOnly s := by
  intro ⟨hp, hd, _⟩
  have hk : s.kind = .researchInstitute := hp.1.1
  have hi : s.kind = .developmentInstitute := hd.1
  rw [hk] at hi
  cases hi

end BihLaw.Findings.Bih1724
