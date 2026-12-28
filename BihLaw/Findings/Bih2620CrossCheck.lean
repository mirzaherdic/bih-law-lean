import BihLaw.Defeasible

/-!
# BIH-2620, cross-check (MH-2745): no hiring for a year after a surplus employee left, against the placement of another employer's surplus employee

Written from the articles, before the first module was opened.

* Kolektivni ugovor za zaposlene u institucijama BiH (14/25) čl. 15: '(1) Ako zaposlenom prestane radni odnos zbog prekobrojnosti, ima pravo na otpremninu …
  (2) Poslodavac ne može u roku od jedne godine od prestanka radnog odnosa zaposlenom iz stava (1) ovog člana, zaposliti drugo lice koje ima istu
  kvalifikaciju, ispunjava posebne uslove ili stepen stručne spreme.' An employer is an institution of BiH that employs someone under any act (čl. 4 st. 1).
* Zakon o radu u institucijama BiH čl. 87 st. 3: 'Ako je Pravilnikom poslodavca ukinuto radno mjesto, zaposlenik, koji je radio na tom radnom mjestu, bez javnog
  oglasa postavlja se na drugo upražnjeno radno mjesto koje odgovara njegovoj stručnoj spremi kod drugog poslodavca na istom nivou.'

**The content of čl. 87 st. 3.** 'Postavlja se' is read as an order. But čl. 8 st. 7 has the employer only 'pokušati' to fill a vacancy so, and the rulebook on
internal transfer (čl. 12 st. 3) counts with employers who do not accept. On the weaker reading the law still allows the placement, and the ban meets the
permission: `conflict_if_permission`.

**The agreement's reference to the laws.** Čl. 8: 'Prijem, raspoređivanje i prestanak rada zaposlenog … vrši se u skladu sa zakonima koji regulišu radnopravni
status zaposlenih'. If it takes the placements that the law orders out of the ban of čl. 15 st. 2, nothing collides (`no_collision_if_reference_excepts`), and
the ban keeps a field of its own: hiring by public competition (`ban_left_if_reference_excepts`). The words are no 'osim ako'. This is the main doubt, to be
settled in the comparison (`docs/method/conflicts.md`, "A law that refers a matter to another law").

**Rank.** The agreement stands below the law (law čl. 91 st. 1: 'u skladu sa zakonom i drugim propisima').
-/

namespace BihLaw.Findings.Bih2620CrossCheck

/-- An institution of BiH with a vacant post, one of its former employees, and another person who could fill the post. -/
structure Case where
  /-- The institution is financed from the budget (agreement čl. 3 st. 2) and falls under the labour law (law čl. 2 a). -/
  budgetInstitution : Bool
  /-- A former employee's employment here ended 'zbog prekobrojnosti'. -/
  formerLeftAsSurplus : Bool
  /-- Days since then. -/
  daysSince : Nat
  /-- The other person has the former employee's qualification. -/
  sameQualification : Bool
  /-- 'ispunjava posebne uslove'. -/
  meetsSpecialConditions : Bool
  /-- 'ili stepen stručne spreme'. -/
  sameDegree : Bool
  /-- The other person's post at another employer was abolished by that employer's rulebook, and the person worked on it. -/
  postAbolishedElsewhere : Bool
  /-- The other person is an 'zaposlenik' under an employment contract (law čl. 2 b), not a civil servant. -/
  contractEmployee : Bool
  /-- The two employers are 'na istom nivou'. -/
  sameLevel : Bool
  /-- The post here is vacant. -/
  vacant : Bool
  /-- The post matches the other person's 'stručna sprema'. -/
  matchesTraining : Bool

/-- What is done with the vacant post. -/
inductive Act where
  /-- The other person is employed on it. -/
  | employOther
  /-- The former employee is taken back. -/
  | takeBackFormer
  /-- It stays empty. -/
  | leaveVacant
  deriving DecidableEq

def agreementSource : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Kolektivni ugovor za zaposlene u institucijama Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 14/25", article := "čl. 15 st. 2" }

def lawSource : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o radu u institucijama Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 26/04, 7/05, 48/05, 60/10, 32/13, 93/17, 59/22, 88/23", article := "čl. 87 st. 3" }

/-- The conditions of čl. 87 st. 3: an employee whose post another employer's rulebook abolished; a vacant post here that matches the training; the same level. -/
def Surplus (s : Case) : Prop :=
  s.budgetInstitution = true ∧ s.contractEmployee = true ∧ s.postAbolishedElsewhere = true ∧ s.vacant = true ∧ s.matchesTraining = true ∧
    s.sameLevel = true

/-- Čl. 15 st. 2. Conditions: an institution whose employee left as surplus, for a year; the other person has the same qualification, meets the special
conditions or has the same degree (three alternatives, as the article joins them). Content: do not employ the other person. -/
def ban : Norm Case Act :=
  { source := agreementSource
    scope := fun s => s.budgetInstitution = true ∧ s.formerLeftAsSurplus = true ∧ s.daysSince ≤ 365 ∧
      (s.sameQualification = true ∨ s.meetsSpecialConditions = true ∨ s.sameDegree = true)
    deontic := .duty fun _ c => c ≠ .employOther }

/-- Čl. 87 st. 3 as an order: the employee is placed on the vacant post. -/
def placement : Norm Case Act :=
  { source := lawSource, scope := Surplus, deontic := .duty fun _ c => c = .employOther }

/-- Čl. 87 st. 3 on the weaker reading: the employee may be placed there without a public competition. -/
def placementAllowed : Norm Case Act :=
  { placement with deontic := .permission fun _ c => c = .employOther }

/-- A ministry let a lawyer go as surplus 90 days ago. Another lawyer's post there has fallen vacant since. An agency of BiH abolishes the post of its own
lawyer, employed under a contract, who has the same qualification. -/
def witness : Case := ⟨true, true, 90, true, true, true, true, true, true, true, true⟩

theorem ban_applies : ban.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide, Or.inl rfl⟩

theorem surplus_witness : Surplus witness := ⟨rfl, rfl, rfl, rfl, rfl, rfl⟩

/-- **BIH-2620.** The ministry must place the agency's lawyer on the vacant post and may not employ them. -/
theorem conflict : GenuineConflict ban placement :=
  ⟨witness, ⟨ban_applies, Norm.applies_of_no_exceptions rfl surplus_witness, fun _ h => h.1 h.2⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The conflict stays if the law only allows the placement. -/
theorem conflict_if_permission : GenuineConflict ban placementAllowed :=
  ⟨witness, ⟨ban_applies, Norm.applies_of_no_exceptions rfl surplus_witness, .employOther, rfl, fun h => h rfl⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: after the year nothing collides. -/
theorem no_collision_after_a_year (s : Case) (h : 365 < s.daysSince) : ¬ Collide ban placement s :=
  fun hc => absurd hc.1.1.2.2.1 (Nat.not_le_of_lt h)

/-- The ban read with čl. 8 of the agreement: what the laws on the status of employees say of placement goes before it. -/
def banWithReference : Norm Case Act :=
  { ban with exceptions := [{ source := { agreementSource with article := "čl. 8" }, holds := Surplus }] }

/-- Control: on that reading nothing collides, whether the law orders the placement or allows it. -/
theorem no_collision_if_reference_excepts (s : Case) :
    ¬ Collide banWithReference placement s ∧ ¬ Collide banWithReference placementAllowed s :=
  ⟨fun hc => not_collide_of_defeated_left (a := banWithReference) (b := placement) ⟨_, List.Mem.head _, hc.2.1.1⟩ hc,
    fun hc => not_collide_of_defeated_left (a := banWithReference) (b := placementAllowed) ⟨_, List.Mem.head _, hc.2.1.1⟩ hc⟩

/-- The same vacancy, and an applicant from outside with the same qualification. -/
def applicant : Case := { witness with postAbolishedElsewhere := false }

/-- The reference would not empty the ban: it still covers someone hired by public competition. -/
theorem ban_left_if_reference_excepts : banWithReference.applies applicant := by
  refine ⟨⟨rfl, rfl, by decide, Or.inl rfl⟩, ?_⟩
  intro e hm
  cases hm with
  | head => exact fun h => absurd h.2.2.1 (by decide)
  | tail _ h => cases h

/-- Reading not taken: 'posebni propisi' in čl. 5 st. 1 of the agreement ('na sva pitanja … koja nisu uređena posebnim propisima') takes in the labour law of the
institutions. The agreement calls the general labour rules 'propisi o radnim odnosima' (čl. 1). On this reading the agreement settles the pair for the law. -/
theorem settled_if_labour_law_is_special :
    Settled placement { ban with yields := fun src => src.act = lawSource.act } := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact absurd (show Rank.bylaw = Rank.law from hp.2.1) (by decide)
  | posterior => exact absurd (show Rank.bylaw = Rank.law from hp.2.1) (by decide)
  | superior => exact hp.2 rfl
  | express => exact hp.elim (fun h => h) (fun h => h.1)

end BihLaw.Findings.Bih2620CrossCheck
