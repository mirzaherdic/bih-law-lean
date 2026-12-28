import BihLaw.Defeasible

/-!
# BIH-2918, cross-check (MH-2737): the six-month ban on the activity in Bosansko-podrinjski kanton

Second formalization, made from the claim and the articles alone (`docs/method/cross-check.md`).

* Bosansko-podrinjski kanton, Закон о набављању, држању и ношењу оружја и муниције čl. 76 st. 3: '… а за прекршаје из
  става (1) тачке б), ц), г), и), у), в), з), аа), цц), дд), ее), фф) и изрећи ће се и заштитна мјера забране вршења
  дјелатности у трајању од шест мјесеци'; čl. 77 st. 3: '… а за прекршаје из става (1) тачка ј) изрећи ће се и заштитна
  мјера забране вршења дјелатности у трајању од шест мјесеци'.
* FBiH Zakon o prekršajima čl. 29 st. 2: 'Trajanje zaštitne mjere predstavlja najkraći period potreban da se okrivljeni
  spriječi da počini sličan prekršaj, kao što je određeno od suda, uzimajući u obzir sve olakšavajuće i otežavajuće
  okolnosti …'; čl. 32 st. 3 (a natural person: 'Sud može …' on two conditions, 'od tri mjeseca do jedne godine'), st. 4 (a
  legal person: 'Sud može … u periodu do šest mjeseci'); čl. 12 st. 2; čl. 113 st. 2.
-/

namespace BihLaw.Findings.Bih2918CrossCheck

inductive Okrivljeni where
  | pravnoLice
  /-- 'подузетник' is a natural person (čl. 5 of the cantonal law). -/
  | poduzetnik
  deriving DecidableEq, Repr

/-- A court that finds an offender responsible for a misdemeanour of čl. 76 st. 1 or čl. 77 st. 1. -/
structure Slucaj where
  okrivljeni : Okrivljeni
  clan : Nat
  /-- The item of st. 1, in Latin letters. -/
  tacka : String
  /-- Committed in carrying on the activity. -/
  vrseciDjelatnost : Bool
  /-- The court has found that going on with the activity could lead to new misdemeanours. -/
  sudUtvrdioOpasnost : Bool
  /-- The shortest period, in months, the court has determined to be needed to prevent a similar misdemeanour. -/
  potrebnoMjeseci : Nat

/-- The court's decision on the ban: none, or a ban of so many months. -/
abbrev Odluka := Option Nat

def tacke76 : List String := ["b", "c", "g", "i", "u", "v", "z", "aa", "cc", "dd", "ee", "ff"]

/-- Čl. 76 st. 3 and 77 st. 3: 'изрећи ће се … у трајању од шест мјесеци', without condition or choice of length. -/
def kanton : Norm Slucaj Odluka :=
  { source := { jurisdiction := .canton "Bosansko-podrinjski", rank := .law
                act := "Закон о набављању, држању и ношењу оружја и муниције"
                gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 10/17, 13/19, 11/21, 16/23"
                article := "čl. 76 st. 3, čl. 77 st. 3" }
    enacted := 20171026
    scope := fun s => (s.clan = 76 ∧ s.tacka ∈ tacke76) ∨ (s.clan = 77 ∧ s.tacka = "j")
    deontic := .duty fun _ c => c = some 6 }

def izvorZP : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o prekršajima"
    gazette := "Službene novine Federacije BiH 63/14, 19/25"
    article := "čl. 29 st. 2, čl. 32 st. 3, 4, čl. 12 st. 2, čl. 113 st. 2" }

/-- A ban of `m` months keeps the limits of čl. 32 st. 3 or 4 and the length of čl. 29 st. 2. -/
def dopustenaZabrana (s : Slucaj) (m : Nat) : Prop :=
  m = s.potrebnoMjeseci ∧
    match s.okrivljeni with
    | .pravnoLice => m ≤ 6
    | .poduzetnik => s.vrseciDjelatnost = true ∧ s.sudUtvrdioOpasnost = true ∧ 3 ≤ m ∧ m ≤ 12

/-- 'Sud može': no ban, or one within the limits. Čl. 113 st. 2 puts this law before other laws in the Federation
(`overrides`; across two legal orders it has no settling force in the framework). -/
def federacija : Norm Slucaj Odluka :=
  { source := izvorZP, enacted := 20140814, scope := fun _ => True
    overrides := fun src => src.rank = .law
    deontic := .permission fun s c => c = none ∨ ∃ m, c = some m ∧ dopustenaZabrana s m }

/-- Čl. 29 st. 2 and 32 as a limit: whoever bans, bans for the period found needed and within čl. 32. -/
def granica : Norm Slucaj Odluka :=
  { federacija with deontic := .duty fun s c => ∀ m, c = some m → dopustenaZabrana s m }

/-- An authorised dealer, a company, that did not report a sale of ammunition in time (čl. 76 st. 1 tač. aa). If a ban is
needed at all, the court finds two months enough. -/
def trgovac : Slucaj :=
  { okrivljeni := .pravnoLice, clan := 76, tacka := "aa", vrseciDjelatnost := true, sudUtvrdioOpasnost := false
    potrebnoMjeseci := 2 }

/-- An entrepreneur who sold ammunition to someone without a valid weapon document (čl. 77 st. 1 tač. j); the court has
found no danger of new misdemeanours. -/
def poduzetnik : Slucaj :=
  { trgovac with okrivljeni := .poduzetnik, clan := 77, tacka := "j", potrebnoMjeseci := 6 }

theorem nerijeseno {a b : Norm Slucaj Odluka} (ha : a.source.jurisdiction = .canton "Bosansko-podrinjski")
    (hb : b.source.jurisdiction = .fbih) (hya : ¬ a.yields b.source) (hyb : ¬ b.yields a.source) :
    ¬ Settled a b ∧ ¬ Settled b a :=
  unsettled_of_order_ne (by rw [ha, hb]; simp) hya hyb

/-- **The conflict.** For the company's misdemeanour the cantonal law orders a ban of six months; the federal law allows the
court to impose none (čl. 32 st. 4), or one of two months (čl. 29 st. 2). -/
theorem conflict : GenuineConflict federacija kanton :=
  ⟨trgovac, ⟨Norm.applies_of_no_exceptions rfl trivial,
      Norm.applies_of_no_exceptions rfl (by simp [kanton, trgovac, tacke76]),
      none, Or.inl rfl, by simp⟩,
    (nerijeseno (a := kanton) (b := federacija) rfl rfl (fun h => h) (fun h => h)).symm⟩

/-- The length alone also collides: six months is not the two months the court found needed. This does not depend on reading
'može' as leave to impose no ban. -/
theorem conflict_trajanje : GenuineConflict kanton granica :=
  ⟨trgovac, ⟨Norm.applies_of_no_exceptions rfl (by simp [kanton, trgovac, tacke76]),
      Norm.applies_of_no_exceptions rfl trivial,
      fun c ⟨h1, h2⟩ => by
        have h := h2 6 h1
        simp [dopustenaZabrana, trgovac] at h⟩,
    nerijeseno rfl rfl (fun h => h) (fun h => h)⟩

/-- For the entrepreneur (čl. 77 st. 3) the canton orders a ban čl. 32 st. 3 does not let the court impose, even where six
months would be the right length. -/
theorem conflict_poduzetnik : GenuineConflict kanton granica :=
  ⟨poduzetnik, ⟨Norm.applies_of_no_exceptions rfl (by simp [kanton, poduzetnik]),
      Norm.applies_of_no_exceptions rfl trivial,
      fun c ⟨h1, h2⟩ => by
        have h := h2 6 h1
        simp [dopustenaZabrana, poduzetnik, trgovac] at h⟩,
    nerijeseno rfl rfl (fun h => h) (fun h => h)⟩

/-- Control: where the federal law allows a six-month ban, imposing it honours the canton's duty and the federal limits. -/
theorem spojivo_kad_je_potrebno_sest (s : Slucaj) (h : dopustenaZabrana s 6) :
    ¬ GenuineConflictAt kanton granica s := by
  intro ⟨⟨_, _, hc⟩, _⟩
  refine hc (some 6) ⟨rfl, ?_⟩
  intro m hm
  cases hm
  exact h

end BihLaw.Findings.Bih2918CrossCheck
