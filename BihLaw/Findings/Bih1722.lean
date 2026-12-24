import BihLaw.Defeasible

/-!
# BIH-1722: research centres in Tuzlanski kanton: three researchers are enough (law čl. 54) vs entry in the Register only with four or five (rulebook čl. 3 st. 2 tač. c)

Formalized in MH-1268. Acts: Zakon o naučnoistraživačkom radu (Službene novine Tuzlanskog kantona 14/17, 8/21, 16/22, 9/23, 3/24, 2/25,
18/25; "the law") and Pravilnik o uslovima i postupku upisa naučnoistraživačkih organizacija u Registar naučnoistraživačkih
organizacija (15/18, 18/22; "the rulebook"), the minister's bylaw under čl. 59 st. 4 of the law.

**Witness.** A research centre of a company, with a programme, the premises and equipment it needs and exactly three competent
researchers employed full time, one in a scientific title and two research associates. It meets čl. 54 st. 1 a) to c) of the law, so
it may do research in the general interest. The rulebook refuses its entry for want of a fourth researcher, and without entry it may not.

**Entry and work.** Law čl. 59 st. 1: 'Ministarstvo vodi Registar, a u Registar se upisuju samo organizacije koje ispunjavaju uslove
za obavljanje naučnoistraživačkog rada, u skladu sa ovim zakonom.' St. 2: 'Naučnoistraživačke organizacije koje nisu upisane ili su
izbrisane iz Registra ne mogu učestvovati u ostvarivanju programa iz člana 16. ovog zakona.' The law therefore allows an
organisation that meets its conditions to do the work **as an entered organisation**, and the conditions of entry are those of the
law. The conduct records both facts, entry and work; work without entry is not allowed by the law either (`only_through_entry`).

**The power of the minister.** Čl. 59 st. 4: 'Propisom koji donosi ministar bliže se uređuju uslovi i postupak upisa …'. 'Bliže'
lets the minister detail the law's conditions; the law contains no clause giving way to the bylaw, so `yields` stays empty. The law
is the higher norm (`law_prevails`), which does not settle the collision.

**Who item c) is for (decided in MH-1268).** Item c) of čl. 3 st. 2 says 'kompetentna za oblast nauke kojom se institut bavi', the words
of law čl. 39 and 41 on institutes. It is read here as a condition for every research organisation:
* the lead-in of st. 2 names its addressee: 'naučnoistraživačka organizacija prilikom upisa u Registar mora da ima';
* where st. 2 means institutes only it says so: item d) 'program … podmlatka (za naučnoistraživačke institute)'. Item c) has no such words;
* čl. 4 st. 3 has every applicant file 'dokaz da naučnoistraživačka organizacija … ima potreban broj naučnih radnika u skladu sa članom
  3. stav (2) tačka c), odnosno stav (3)', again beside a document marked '(za naučnoistraživačke institute)'; an incomplete
  application is rejected (čl. 5 st. 4);
* the rulebook states no other number for centres or associations.
On the other reading ('institut' limits the item) nothing collides: `no_collision_if_institutes_only`. The finding rests on this reading.
-/

namespace BihLaw.Findings.Bih1722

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
  /-- it has a programme of research or of research and development -/
  programme : Bool
  /-- researchers it employs full time -/
  fullTime : Nat
  /-- of them, in a scientific title (naučno zvanje) -/
  scientificTitle : Nat
  /-- of them, counted as istraživač saradnik or higher -/
  associateOrHigher : Nat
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

/-- čl. 54 st. 1 tač. b: 'kompetentna za istraživanje i razvoj iz oblasti istraživanja koja su od interesa za pravno lice u čijem je sastavu istraživački centar'. -/
def competent : OpenTerm Organisation :=
  { term := "kompetentna za istraživanje i razvoj iz oblasti istraživanja koja su od interesa za pravno lice u čijem je sastavu istraživački centar"
    source := lawSource "čl. 54 st. 1 tač. b"
    decidedBy := "the Ministry of Education and Science of Tuzlanski kanton, after the opinion of the Cantonal Council"
    why := "the law gives no measure of competence beyond the titles it counts separately" }

/-- čl. 54 st. 1 tač. c: 'prostor, opremu i druga potrebna sredstva za ostvarivanje programa i projekata'. -/
def means : OpenTerm Organisation :=
  { term := "prostor, opremu i druga potrebna sredstva za ostvarivanje programa i projekata"
    source := lawSource "čl. 54 st. 1 tač. c"
    decidedBy := "the Ministry of Education and Science of Tuzlanski kanton, after the opinion of the Cantonal Council"
    why := "what is needed depends on the centre's programme; the law names no list" }

/-- Law čl. 54 st. 1: 'Istraživački centar može obavljati naučnoistraživački, odnosno istraživačkorazvojni rad radi ostvarenja općeg
interesa iz člana 16. ovog zakona, ako: a) ima program …, b) ima u radnom odnosu sa punim radnim vremenom najmanje tri istraživača
kompetentna … od kojih je najmanje jedan istraživač u naučnom zvanju i najmanje dva istraživača u zvanju istraživač saradnik ili višem
zvanju i c) ima prostor, opremu i druga potrebna sredstva …'. All conditions are encoded. Allowed: the work, as an entered
organisation (čl. 59 st. 1 and 2). -/
def centreMayWork : Norm Organisation Conduct :=
  { source := lawSource "čl. 54 st. 1"
    enacted := 20171017
    scope := fun s => s.kind = .researchCentre ∧ s.programme = true ∧
      (3 ≤ s.fullTime ∧ 1 ≤ s.scientificTitle ∧ 2 ≤ s.associateOrHigher) ∧ competent.Holds s ∧ means.Holds s
    deontic := .permission fun _ c => c.generalInterestWork = true → c.entered = true }

/-- Rulebook čl. 3 st. 3: 'Naučnoistraživački institut u oblasti društvenih i humanističkih nauka pored uslova utvrđenih u stavu (1) i
stavu (2) tačke a), b), d) i e) ovog člana, prilikom upisa u Registar mora da ima … najmanje dva naučna radnika …'. For these
institutes items c) and f) of st. 2 do not apply. -/
def socialSciences : Exception Organisation :=
  { source := rulebookSource "čl. 3 st. 3"
    holds := fun s => s.kind = .researchInstitute ∧ s.socialSciencesOrHumanities = true }

/-- The number of item c), read most favourably to the applicant: either half of the item is enough, since the slash does not say
which half is for whom. First half: 'najmanje četiri naučna radnika …, od kojih dva istraživača u naučnom zvanju i dva
istraživača u zvanju istraživač saradnik ili višem zvanju'. Second half: 'najmanje¸pet naučnih radnika …, od kojih najmanje dva naučna
radnika u naučnom zvanju i najmanje tri naučna radnika u zvanju istraživač saradnik ili višem zvanju'. That the staff must also be
competent is left out of what is required: the bylaw's demand is only weaker for it. -/
def StaffOfItemC (s : Organisation) : Prop :=
  (4 ≤ s.fullTime ∧ 2 ≤ s.scientificTitle ∧ 2 ≤ s.associateOrHigher) ∨
    (5 ≤ s.fullTime ∧ 2 ≤ s.scientificTitle ∧ 3 ≤ s.associateOrHigher)

/-- Rulebook čl. 3 st. 2 tač. c: 'Pored uslova iz stava (1) ovog člana naučnoistraživačka organizacija prilikom upisa u Registar mora
da ima: … c) u radnom odnosu sa punim radnim vremenom najmanje četiri naučna radnika …'. Condition encoded: the applicant is a
research organisation (law čl. 34). Compliant: it is entered only with that staff. Exception: st. 3. -/
def staffForEntry : Norm Organisation Conduct :=
  { source := rulebookSource "čl. 3 st. 2 tač. c"
    enacted := 20181019
    scope := fun s => s.kind ≠ .other
    exceptions := [socialSciences]
    deontic := .duty fun s c => c.entered = true → StaffOfItemC s }

/-- A company's research centre with a programme and three full-time researchers: one in a scientific title, two associates. -/
def witness : Organisation :=
  { kind := .researchCentre, socialSciencesOrHumanities := false, programme := true
    fullTime := 3, scientificTitle := 1, associateOrHigher := 2 }

theorem witness_lacks_staff : ¬ StaffOfItemC witness := by
  unfold StaffOfItemC; decide

/-- The centre meets every condition of čl. 54, once the Ministry finds its three researchers competent and its means sufficient, and is a research
organisation without the staff of item c): the law allows entry and work, the rulebook forbids the entry. -/
theorem collision (h : Determined [competent, means] witness) : Collide centreMayWork staffForEntry witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide, h _ (by simp), h _ (by simp)⟩, ⟨fun hk => Kind.noConfusion hk, ?_⟩,
    ⟨true, true⟩, fun _ => rfl, fun hn => absurd (hn rfl) witness_lacks_staff⟩
  intro e he hs
  cases List.mem_singleton.1 he
  exact absurd hs.1 (by decide)

/-- Law against bylaw, neither yielding: no reconciling rule decides. -/
theorem unsettled : ¬ Settled centreMayWork staffForEntry ∧ ¬ Settled staffForEntry centreMayWork :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- The conflict. The centre meets every condition of čl. 54, once the Ministry finds its three researchers competent and its means sufficient, and is a research
organisation without the staff of item c): the law allows entry and work, the rulebook forbids the entry. -/
theorem conflict (h : Determined [competent, means] witness) : GenuineConflict centreMayWork staffForEntry :=
  ⟨witness, collision h, unsettled⟩

/-- The law is the norm to apply (*lex superior*): the rulebook's condition is unlawful where it refuses the witness. -/
theorem law_prevails (h : Determined [competent, means] witness) : Prevails centreMayWork staffForEntry witness :=
  (superior_beats_posterior (a := centreMayWork) (b := staffForEntry) rfl (by decide) (fun h => h) (fun h => h) (collision h).1 (collision h).2.1).2

/-- The law allows the work only to an entered organisation (čl. 59 st. 2), so staying out of the Register is no way to use the
permission: whoever does the work as the law allows is entered. -/
theorem only_through_entry {s : Organisation} {c : Conduct} (hw : c.generalInterestWork = true)
    (ha : c.generalInterestWork = true → c.entered = true) (hr : c.entered = true → StaffOfItemC s) : StaffOfItemC s :=
  hr (ha hw)

/-- The reading **not** taken: item c) is for institutes only. -/
def staffForInstitutesOnly : Norm Organisation Conduct :=
  { staffForEntry with scope := fun s => s.kind = .researchInstitute ∨ s.kind = .developmentInstitute }

/-- On that reading the two norms never govern the same organisation. -/
theorem no_collision_if_institutes_only (s : Organisation) : ¬ Collide centreMayWork staffForInstitutesOnly s := by
  intro ⟨hp, hd, _⟩
  have hk : s.kind = .researchCentre := hp.1.1
  have hi : s.kind = .researchInstitute ∨ s.kind = .developmentInstitute := hd.1
  rw [hk] at hi
  rcases hi with h | h <;> cases h

/-- With the staff of the rulebook's first half nothing collides: the conflict is confined to centres below it. -/
theorem no_collision_with_staff {s : Organisation} (hs : StaffOfItemC s) : ¬ Collide centreMayWork staffForEntry s :=
  fun ⟨_, _, _, _, hn⟩ => hn fun _ => hs

end BihLaw.Findings.Bih1722
