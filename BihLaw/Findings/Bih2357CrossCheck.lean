import BihLaw.Defects

/-!
# BIH-2357, cross-check (MH-2172): a citizen's own data from the central record of citizens

Written from the articles, before the first module was opened.
* Uputstvo 27/00 čl. 7 st. 1: 'Državljani BiH imaju pravo da budu obaviješteni da li se podaci koji se odnose na njih drže u centralnoj evidenciji, kao i pravo da dobiju te podatke u
  jasnoj formi.' Čl. 2 st. 1: the record is kept in the Ministry of Civil Affairs and Communications (now the Ministry of Civil Affairs). Čl. 7 st. 3: protection where the
  authorities do not act under this article, so the right is a duty of the Ministry.
* Čl. 5: 'Podaci iz centralne evidencije daju se samo na osnovu ovlaštenja ministra i dva zamjenika ministra.'
* State Zakon o ministarstvima čl. 20 st. 3: 'Ministar ima jednog zamjenika ministra'. The Zakon o Vijeću ministara čl. 7 st. 1 says the same, 'osim ministra odbrane, koji ima
  dva zamjenika ministra'; that minister does not keep this record.

**The reading decides.**
* *Čl. 5 also holds for what čl. 7 gives* ('samo', no exception for the citizen's own data): no conduct complies (`defect`).
* *Čl. 7 is the special rule for the citizen's own data*: čl. 5 covers data given to anyone, čl. 7 only data given to the person they are about. In one act the narrower rule prevails
  (`right_settled_over_authorisation`), the citizen gets the data without the authorisation, and the duty can be met (`possible_if_right_is_special`).
No clause of the act says which. The act had sense on both readings in 2000, when it took for granted that there were two deputies (`possible_with_two_deputies`).
-/

namespace BihLaw.Findings.Bih2357CrossCheck

inductive Ministry where
  | civilAffairs
  | defence
  | other
  deriving DecidableEq

/-- Someone asks a ministry for data from the central record of citizens. -/
structure Request where
  /-- Who keeps the record and is asked. -/
  keeper : Ministry
  /-- The person the data are about is a citizen of BiH. -/
  citizen : Bool
  /-- That person is the one who asks. -/
  aboutSelf : Bool
  /-- The data are in the record. -/
  held : Bool
  /-- The data themselves are asked for, not only whether any are held. -/
  asksForData : Bool

/-- What the ministry does. -/
structure Conduct where
  givesData : Bool
  ministerAuthorises : Bool
  /-- How many deputies of that minister give their authorisation. -/
  deputiesAuthorising : Nat

def instruction (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw
    act := "Uputstvo o vođenju centralne evidencije lica koja su stekla državljanstvo BiH putem naturalizacije"
    gazette := "Službeni glasnik BiH 27/00", article := article }

/-- Zakon o ministarstvima čl. 20 st. 3 ('jednog zamjenika ministra'), with the one exception of Zakon o Vijeću ministara čl. 7 st. 1. -/
def deputiesByLaw : Ministry → Nat
  | .defence => 2
  | _ => 1

/-- Čl. 5: data are given only on the authorisation of the minister and two deputies. -/
def AuthorisedIfGiven (c : Conduct) : Prop :=
  c.givesData = true → c.ministerAuthorises = true ∧ 2 ≤ c.deputiesAuthorising

/-- Čl. 7 st. 1, second right: a citizen whose data are in the record of čl. 2 asks for them. -/
def OwnData (s : Request) : Prop :=
  s.keeper = .civilAffairs ∧ s.citizen = true ∧ s.aboutSelf = true ∧ s.held = true ∧ s.asksForData = true

/-- Čl. 7 st. 1 read with čl. 5. To comply the Ministry gives the data (čl. 7), with the authorisation čl. 5 asks for, and no more deputies can authorise than the law gives the
minister. -/
def giveOwnData : Norm Request Conduct :=
  { source := instruction "čl. 7 st. 1"
    enacted := 20001027
    scope := OwnData
    deontic := .duty fun s c => c.givesData = true ∧ AuthorisedIfGiven c ∧ c.deputiesAuthorising ≤ deputiesByLaw s.keeper }

def witness : Request := { keeper := .civilAffairs, citizen := true, aboutSelf := true, held := true, asksForData := true }

/-- The witness: a naturalised citizen entered in the central record asks the Ministry of Civil Affairs for their own data. Čl. 7 st. 1 gives the right; čl. 5 asks for two deputies,
and the minister has one. -/
theorem defect : ImpossibleDuty giveOwnData := by
  refine ⟨witness, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, rfl⟩, ?_⟩
  intro c ⟨hg, ha, hd⟩
  have h2 := (ha hg).2
  have h1 : c.deputiesAuthorising ≤ 1 := hd
  omega

/-! ## Controls -/

/-- The same duty under a law that gives the minister two deputies. -/
def giveOwnDataTwoDeputies : Norm Request Conduct :=
  { giveOwnData with deontic := .duty fun _ c => c.givesData = true ∧ AuthorisedIfGiven c ∧ c.deputiesAuthorising ≤ 2 }

/-- With two deputies the duty can be met: the number in the law is what makes it impossible. -/
theorem possible_with_two_deputies : ¬ ImpossibleDuty giveOwnDataTwoDeputies :=
  not_impossibleDuty_of_meetable rfl fun _ _ => ⟨⟨true, true, 2⟩, rfl, fun _ => ⟨rfl, Nat.le_refl 2⟩, Nat.le_refl 2⟩

/-- Čl. 7 st. 1 as the special rule for the citizen's own data, which čl. 5 does not reach. -/
def giveOwnDataSpecial : Norm Request Conduct :=
  { giveOwnData with deontic := .duty fun s c => c.givesData = true ∧ c.deputiesAuthorising ≤ deputiesByLaw s.keeper }

theorem possible_if_right_is_special : ¬ ImpossibleDuty giveOwnDataSpecial :=
  not_impossibleDuty_of_meetable rfl fun _ _ => ⟨⟨true, false, 0⟩, rfl, Nat.zero_le _⟩

/-- Čl. 5 as a norm of its own: whoever asks for data from the record. -/
def authorisation : Norm Request Conduct :=
  { source := instruction "čl. 5"
    enacted := 20001027
    scope := fun s => s.keeper = .civilAffairs ∧ s.held = true ∧ s.asksForData = true
    deontic := .duty fun s c => AuthorisedIfGiven c ∧ c.deputiesAuthorising ≤ deputiesByLaw s.keeper }

/-- Side by side the two articles collide in the witness situation. -/
theorem collide : Collide giveOwnDataSpecial authorisation witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, ?_⟩
  intro c ⟨⟨hg, hd⟩, ha, _⟩
  have h2 := (ha hg).2
  have h1 : c.deputiesAuthorising ≤ 1 := hd
  omega

/-- And the right to one's own data, the narrower rule of the same act, prevails. -/
theorem right_settled_over_authorisation : Settled giveOwnDataSpecial authorisation :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨h.1, h.2.2.2.1, h.2.2.2.2⟩,
      { keeper := .civilAffairs, citizen := true, aboutSelf := false, held := true, asksForData := true }, ⟨rfl, rfl, rfl⟩, fun h => Bool.noConfusion h.2.2.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih2357CrossCheck
