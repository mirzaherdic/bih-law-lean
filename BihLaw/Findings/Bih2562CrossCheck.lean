import BihLaw.Defeasible

/-!
# BIH-2562, cross-check (MH-3086)

Second formalization, written from the claim and the articles in `corpus/` without the first module.

FBiH: may the federal pension institute apply for the health insurance of a person who has asked for a pension and
meets the conditions, but has no decision yet?

**Is he a 'penzioner'?** The law on the unified system does not define the word. Pension insurance law čl. 2 st. 1
tač. h: 'Korisnik penzije je osiguranik, odnosno lice kojem je priznato pravo na penziju'; health insurance law čl. 19
tač. 10 insures 'korisnici penzija', čl. 86 tač. 2 has the institute pay for 'korisnike penzija i korisnike drugih
prava'. The rulebook itself calls these persons 'budućih korisnika prava na penziju'.

**Does a law authorise the institute?** Read for it: law on the unified system čl. 13, 14, 16 (the minister regulates the
procedure, manner and time limits, not who applies); health insurance law čl. 19, 54, 86; pension insurance law čl. 94 to
123 and a search of the whole act for health insurance and the unified system. None does.
-/

namespace BihLaw.Findings.Bih2562CrossCheck

structure Case where
  /-- a request for a pension has been filed -/
  requested : Bool
  /-- 'ispunjava uslove za sticanje prava na penziju' -/
  meetsConditions : Bool
  /-- the right to the pension has been recognised by a decision -/
  recognised : Bool
  /-- the electronic application of čl. 11 st. 2 has been delivered -/
  electronicDelivered : Bool
  /-- a law authorises the institute to apply for this person -/
  lawAuthorises : Bool

/-- What the institute does about the person's health insurance. -/
structure Conduct where
  /-- fills in the form JS3100 -/
  fillsForm : Bool
  /-- applies for the person (the form goes to the Tax Administration as the institute's application) -/
  applies : Bool

def rulebook (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw
    act := "Pravilnik o podnošenju prijava za upis i promjene upisa u Jedinstveni sistem registracije, kontrole i naplate doprinosa"
    gazette := "Službene novine Federacije BiH 73/09, 38/10, 77/10, 9/11, 1/13, 83/14, 1/15, 48/16, 25/17, 53/19, 93/19, 105/21, 20/22, 77/23, 86/26"
    article }

def law (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o Jedinstvenom sistemu registracije, kontrole i naplate doprinosa"
    gazette := "Službene novine Federacije BiH 42/09, 109/12, 86/15, 30/16, 96/21"
    article }

/-- Čl. 11 st. 3: 'Zdravstveno osiguranje budućih korisnika prava na penziju, u periodu od podnošenja zahtjeva za
penzionisanje do dostavljanja prijave elektronskim putem …, za podnosioca zahtjeva koji ispunjava uslove za sticanje
prava na penziju, osigurat će se na način što će Federalni zavod … popuniti obrazac JS3100 u pojedinačnim slučajevima, na
osnovu kojeg će nadležna ispostava Porezne uprave unijeti i obraditi podatke iz prijave'.

Filling in the form is applying: JS3100 'je prijava za osiguranje' (čl. 9 st. 6), the tax office enters the data 'iz
prijave' from it, and čl. 6 st. 2 has the payer 'iz čl. … 11.' file the application; čl. 11 names only the institute. -/
def institutesForm : Norm Case Conduct :=
  { source := rulebook "čl. 11 st. 3"
    scope := fun s => s.requested = true ∧ s.meetsConditions = true ∧ s.electronicDelivered = false
    deontic := .duty fun _ c => c.fillsForm = true ∧ c.applies = true }

/-- Čl. 13 st. 5: 'Federalni zavod za penzijsko i invalidsko osiguranje podnosi: 1) prijavu na osiguranje, odjavu sa
osiguranja i prijavu promjena u osiguranju za penzionere na zdravstveno osiguranje; 2) mjesečnu prijavu podataka o
doprinosima; 3) druge prijave kada je za to zakonom ovlašten.' Item 3 makes every other application depend on a law. -/
def onlyPensioners : Norm Case Conduct :=
  { source := law "čl. 13 st. 5 tač. 1, 3"
    scope := fun _ => True
    deontic := .duty fun s c => c.applies = true → s.recognised = true ∨ s.lawAuthorises = true }

/-- A claimant who meets the conditions, two months before the decision. -/
def witness : Case := ⟨true, true, false, false, false⟩

/-- **The conflict.** Someone stops working, asks for an old-age pension and meets the conditions; there is no decision yet. The
rulebook has the institute apply for that person's health insurance; the law lets it apply for pensioners, and for others only
where a law authorises it. A bylaw against its law, with no clause that orders them. -/
theorem conflict : GenuineConflict institutesForm onlyPensioners := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl trivial, ?_⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩
  intro c ⟨h1, h2⟩
  rcases h2 h1.2 with h | h <;> cases h

/-! ## Controls: the other readings -/

/-- The institute only fills in the form, and the claimant hands it in. -/
def formOnly : Norm Case Conduct :=
  { institutesForm with deontic := .duty fun _ c => c.fillsForm = true }

/-- Then nothing collides. Against it: čl. 6 st. 2 (above). -/
theorem no_conflict_if_claimant_files : ¬ GenuineConflict formOnly onlyPensioners := by
  intro ⟨s, hg⟩
  exact hg.1.2.2 ⟨true, false⟩ ⟨rfl, fun h => by cases h⟩

/-- 'Penzioner' read as including who meets the conditions: an old-age pension runs from the day after the insurance
ended (pension insurance law čl. 106 st. 1). -/
def pensionersByConditions : Norm Case Conduct :=
  { onlyPensioners with
    deontic := .duty fun s c =>
      c.applies = true → s.recognised = true ∨ s.meetsConditions = true ∨ s.lawAuthorises = true }

/-- Then nothing collides. Against it: 'kojem je priznato pravo' and 'budućih korisnika'. -/
theorem no_conflict_if_conditions_suffice : ¬ GenuineConflict institutesForm pensionersByConditions := by
  intro ⟨s, hg⟩
  exact hg.1.2.2 ⟨true, true⟩ ⟨⟨rfl, rfl⟩, fun _ => Or.inr (Or.inl hg.1.1.1.2.1)⟩

/-- Where a law does authorise the institute, nothing collides. -/
theorem no_conflict_where_authorised (s : Case) (h : s.lawAuthorises = true) :
    ¬ GenuineConflictAt institutesForm onlyPensioners s :=
  fun hg => hg.1.2.2 ⟨true, true⟩ ⟨⟨rfl, rfl⟩, fun _ => Or.inr h⟩

end BihLaw.Findings.Bih2562CrossCheck
