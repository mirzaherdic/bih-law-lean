import BihLaw.Defeasible

/-!
# BIH-1723: scientific associations in Tuzlanski kanton: two members in a scientific title are enough (law čl. 57) vs entry in the Register only with four or five researchers employed full time (rulebook čl. 3 st. 2 tač. c)

Formalized in MH-1268. Acts: Zakon o naučnoistraživačkom radu (Službene novine Tuzlanskog kantona 14/17, 8/21, 16/22, 9/23, 3/24, 2/25,
18/25; "the law") and Pravilnik o uslovima i postupku upisa naučnoistraživačkih organizacija u Registar naučnoistraživačkih
organizacija (15/18, 18/22; "the rulebook"), the minister's bylaw under čl. 59 st. 4 of the law.

**Witness.** An association of university teachers with two members in a scientific title and no employees. It meets the one
condition the law sets, so it may do research in the general interest. The rulebook refuses its entry, and without entry it may not.

**Why čl. 57 gives a permission.** Its words state a necessary condition: 'Udruženje mora imati najmanje dva člana u naučnom zvanju da
bi moglo obavljati naučnoistraživačku djelatnost radi ostvarenja općeg interesa iz člana 16. ovog zakona.' The permission is that of
čl. 17 st. 1: 'Programe iz člana 16. stav (1) ovog zakona mogu ostvarivati: … naučnoistraživačke organizacije … na način i pod uslovima
utvrđenim ovim zakonom.' Associations are such organisations (čl. 34 tač. g), the conditions are those 'utvrđenim ovim zakonom', and
for associations the law has one, čl. 57 (titled 'Uslovi za rad udruženja'), whose fulfilment the Ministry establishes (st. 2). On the
reading that čl. 57 only forbids work below two members and čl. 17 leaves room for conditions of a bylaw, there would be no
permission and no conflict.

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

namespace BihLaw.Findings.Bih1723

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
  /-- members in a scientific title (naučno zvanje), employed by it or not -/
  membersInTitle : Nat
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

/-- Law čl. 17 st. 1 with čl. 34 tač. g and čl. 57 st. 1 (quoted above). Conditions encoded: a scientific association; at least two
members in a scientific title. Allowed: the work within the programmes of čl. 16, as an entered organisation (čl. 59 st. 1 and 2). -/
def associationMayWork : Norm Organisation Conduct :=
  { source := lawSource "čl. 57 st. 1, with čl. 17 st. 1"
    enacted := 20171017
    scope := fun s => s.kind = .association ∧ 2 ≤ s.membersInTitle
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

/-- An association with two members in a scientific title and no employees. -/
def witness : Organisation :=
  { kind := .association, socialSciencesOrHumanities := false, membersInTitle := 2
    fullTime := 0, scientificTitle := 0, associateOrHigher := 0 }

theorem witness_lacks_staff : ¬ StaffOfItemC witness := by
  unfold StaffOfItemC; decide

/-- The association has the two members the law asks for and is a research organisation without the staff of item c): the law allows
entry and work, the rulebook forbids the entry. -/
theorem collision : Collide associationMayWork staffForEntry witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩, ⟨fun hk => Kind.noConfusion hk, ?_⟩,
    ⟨true, true⟩, fun _ => rfl, fun hn => absurd (hn rfl) witness_lacks_staff⟩
  intro e he hs
  cases List.mem_singleton.1 he
  exact absurd hs.1 (by decide)

/-- Law against bylaw, neither yielding: no reconciling rule decides. -/
theorem unsettled : ¬ Settled associationMayWork staffForEntry ∧ ¬ Settled staffForEntry associationMayWork :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- The conflict. The association has the two members the law asks for and is a research organisation without the staff of item c): the law allows
entry and work, the rulebook forbids the entry. -/
theorem conflict : GenuineConflict associationMayWork staffForEntry :=
  ⟨witness, collision, unsettled⟩

/-- The law is the norm to apply (*lex superior*): the rulebook's condition is unlawful where it refuses the witness. -/
theorem law_prevails : Prevails associationMayWork staffForEntry witness :=
  (superior_beats_posterior (a := associationMayWork) (b := staffForEntry) rfl (by decide) (fun h => h) (fun h => h) (collision).1 (collision).2.1).2

/-- The law allows the work only to an entered organisation (čl. 59 st. 2), so staying out of the Register is no way to use the
permission: whoever does the work as the law allows is entered. -/
theorem only_through_entry {s : Organisation} {c : Conduct} (hw : c.generalInterestWork = true)
    (ha : c.generalInterestWork = true → c.entered = true) (hr : c.entered = true → StaffOfItemC s) : StaffOfItemC s :=
  hr (ha hw)

/-- The reading **not** taken: item c) is for institutes only. -/
def staffForInstitutesOnly : Norm Organisation Conduct :=
  { staffForEntry with scope := fun s => s.kind = .researchInstitute ∨ s.kind = .developmentInstitute }

/-- On that reading the two norms never govern the same organisation. -/
theorem no_collision_if_institutes_only (s : Organisation) : ¬ Collide associationMayWork staffForInstitutesOnly s := by
  intro ⟨hp, hd, _⟩
  have hk : s.kind = .association := hp.1.1
  have hi : s.kind = .researchInstitute ∨ s.kind = .developmentInstitute := hd.1
  rw [hk] at hi
  rcases hi with h | h <;> cases h

end BihLaw.Findings.Bih1723
