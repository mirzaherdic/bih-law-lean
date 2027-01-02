import BihLaw.Definitions

/-!
# BIH-2854: 'životinja' and 'životinje' (state Zakon o veterinarstvu u BiH čl. 3 tač. 63 against tač. 66): the singular leaves out birds, the plural includes them

Formalized in MH-2012; `definition_defect`, failure `unsatisfiable`. Zakon o veterinarstvu u Bosni i Hercegovini (Službeni glasnik BiH 34/02) čl. 3, 'Pojedinačni termini u ovom zakonu imaju sljedeća značenja':
* tač. 63: 'životinja označava: a) svako četveronožno biće koje nije sisar; b) svakog sisara, osim čovjeka; c) ribe, reptile i ljuskare; d) ostala hladnokrvna bića bilo koje vrste i pčele koje prave med'
* tač. 66: 'životinje označavaju životinje za gajenje, proizvodnju i klanje, i kućne životinje, divljač, gajenu divljač, akvakulturu, životinje koje slobodno žive u vodama, životinje za vršenje eksperimenata, životinje iz zooloških vrtova i druge životinje'
* tač. 17: 'kućne životinje su psi, domaće mačke, domaće ptice, mali glodari, terarijumske, akvarijumske i druge životinje, koje se uzgajaju ili drže za društvo, rekreaciju, zaštitu ili pomoć čovjeku'
* tač. 5: 'Za divljač se smatraju i divlji sisari i ptice, koji slobodno žive na zatvorenom području …'; tač. 8: 'gajena divljač su divlji kopneni sisari, gmizavci i ptice, koji se drže i kolju kao domaće životinje'

**The set.** The term, and the three terms of tač. 66 whose definitions name birds. The other kinds of tač. 66 (tač. 1, 64, 65, 67, 68, 69, 70) and its closing 'druge životinje' take in what is an animal already, so they are the term itself
(`m .zivotinja x` in `def66`) and decide nothing for the witness. 'Druge životinje' in tač. 17 likewise.

**The witness.** A budgerigar kept for company: two legs, no mammal, fish, reptile or crustacean, warm-blooded. By tač. 63 it is no 'životinja'; by tač. 66 with 17 it is.

**The reading** (`Reading`). The theorem rests on `oneTerm`: 'životinje' is the plural of 'životinja', and the list of tač. 63 is complete. The law uses them so: čl. 12 st. 1 has 'imalac životinje' report that 'je životinja oboljela', tač. 14 calls the same
person 'imaoci životinja', čl. 16 st. 6 to 8 passes from 'Životinja u prometu' to 'zdravstveno stanje životinja', and čl. 12 st. 2 puts a flock ('jata') beside the 'zaražene životinje'. Two readings leave no defect: the two words are two terms
(`twoTerms_satisfiable`), or tač. 63 only gives examples and tač. 66 completes it (`openList_satisfiable`). 'Označava' with items a to d, the last of which gathers up 'ostala' beings of one sort only, speaks against the second.
-/

namespace BihLaw.Findings.Bih2854

open BihLaw BihLaw.Definitions

def zvs (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o veterinarstvu u Bosni i Hercegovini", gazette := "Službeni glasnik BiH 34/02", article }

inductive Term where
  | zivotinja
  /-- the plural, a term of its own only on the reading `twoTerms` -/
  | zivotinje
  | kucneZivotinje
  | divljac
  | gajenaDivljac
  deriving DecidableEq, Repr

/-- A living being, with the facts the definitions ask about. -/
structure Bice where
  fourLegged : Bool
  mammal : Bool
  human : Bool
  fishReptileCrustacean : Bool
  coldBlooded : Bool
  honeyBee : Bool
  /-- a dog, a domestic cat, a domestic bird or a small rodent (tač. 17) -/
  dogCatBirdRodent : Bool
  /-- kept for company, recreation, protection or help (tač. 17) -/
  keptForCompany : Bool
  /-- game by the rules on hunting, or a wild mammal or bird living free in a closed area and hunted (tač. 5) -/
  game : Bool
  /-- a wild land mammal, reptile or bird kept and slaughtered like a domestic animal (tač. 8) -/
  farmedGame : Bool
  deriving DecidableEq, Repr

inductive Reading where
  /-- singular and plural of one term, the list of tač. 63 complete (the finding's reading) -/
  | oneTerm
  /-- two terms -/
  | twoTerms
  /-- one term, tač. 63 a list of examples -/
  | openList
  deriving DecidableEq, Repr

/-- The list of tač. 63, a to d. -/
def list63 (x : Bice) : Bool :=
  (x.fourLegged && !x.mammal) || (x.mammal && !x.human) || x.fishReptileCrustacean || (x.coldBlooded || x.honeyBee)

/-- The term tač. 66 defines. -/
def plural : Reading → Term
  | .twoTerms => .zivotinje
  | _ => .zivotinja

def def63 (r : Reading) : Definition Term Bice :=
  { term := .zivotinja, source := zvs "čl. 3 tač. 63", scope := "u ovom zakonu"
    quote := "životinja označava: a) svako četveronožno biće koje nije sisar; b) svakog sisara, osim čovjeka; c) ribe, reptile i ljuskare; d) ostala hladnokrvna bića bilo koje vrste i pčele koje prave med"
    meaning := fun m x => match r with
      | .openList => list63 x || m .zivotinja x
      | _ => list63 x }

def def66 (r : Reading) : Definition Term Bice :=
  { term := plural r, source := zvs "čl. 3 tač. 66", scope := "u ovom zakonu"
    quote := "životinje označavaju životinje za gajenje, proizvodnju i klanje, i kućne životinje, divljač, gajenu divljač, akvakulturu, životinje koje slobodno žive u vodama, životinje za vršenje eksperimenata, životinje iz zooloških vrtova i druge životinje"
    meaning := fun m x => m .kucneZivotinje x || m .divljac x || m .gajenaDivljac x || m .zivotinja x }

def def17 : Definition Term Bice :=
  { term := .kucneZivotinje, source := zvs "čl. 3 tač. 17", scope := "u ovom zakonu"
    quote := "kućne životinje su psi, domaće mačke, domaće ptice, mali glodari, terarijumske, akvarijumske i druge životinje, koje se uzgajaju ili drže za društvo, rekreaciju, zaštitu ili pomoć čovjeku"
    meaning := fun m x => (x.dogCatBirdRodent || m .zivotinja x) && x.keptForCompany }

def def5 : Definition Term Bice :=
  { term := .divljac, source := zvs "čl. 3 tač. 5", scope := "u ovom zakonu"
    quote := "Za divljač se smatraju i divlji sisari i ptice, koji slobodno žive na zatvorenom području, slično kao divljač koja slobodno živi, i koja se lovi u skladu s propisima o lovu"
    meaning := fun _ x => x.game }

def def8 : Definition Term Bice :=
  { term := .gajenaDivljac, source := zvs "čl. 3 tač. 8", scope := "u ovom zakonu"
    quote := "gajena divljač su divlji kopneni sisari, gmizavci i ptice, koji se drže i kolju kao domaće životinje"
    meaning := fun _ x => x.farmedGame }

/-- On the readings with one term the plural names nothing apart: it is the term itself. -/
def same : Definition Term Bice :=
  { term := .zivotinje, source := zvs "čl. 3 tač. 66", scope := "u ovom zakonu", quote := "životinje", meaning := fun m x => m .zivotinja x }

def zivotinja (r : Reading) : DefinitionSet Term Bice :=
  { defs := [def63 r, def66 r, def17, def5, def8] ++ (if r = .twoTerms then [] else [same])
    defined := by
      intro t
      cases t
      · exact ⟨def63 r, by simp, rfl⟩
      · cases r
        · exact ⟨same, by simp, rfl⟩
        · exact ⟨def66 .twoTerms, by simp, rfl⟩
        · exact ⟨same, by simp, rfl⟩
      · exact ⟨def17, by simp, rfl⟩
      · exact ⟨def5, by simp, rfl⟩
      · exact ⟨def8, by simp, rfl⟩
    readings := [
      { words := "životinja označava … životinje označavaju"
        source := zvs "čl. 3 tač. 63, 66"
        taken := match r with
          | .twoTerms => "two terms, each with its own meaning"
          | _ => "the singular and the plural of one term"
        why := "the law passes from one to the other for the same beings (čl. 12 st. 1 and čl. 3 tač. 14; čl. 16 st. 6 to 8), but čl. 3 lists them as two entries. As two terms they do not meet." },
      { words := "označava: a) … d)"
        source := zvs "čl. 3 tač. 63"
        taken := match r with
          | .openList => "examples, completed by tač. 66"
          | _ => "a complete list"
        why := "'označava' says what the word means, and d gathers up the other cold-blooded beings only. A court may still read the list as open, to reach birds." }] }

/-- A budgerigar kept for company. -/
def papagaj : Bice :=
  { fourLegged := false, mammal := false, human := false, fishReptileCrustacean := false, coldBlooded := false, honeyBee := false
    dogCatBirdRodent := true, keptForCompany := true, game := false, farmedGame := false }

/-- A pheasant living free in a closed hunting area: game by tač. 5. -/
def fazan : Bice := { papagaj with dogCatBirdRodent := false, keptForCompany := false, game := true }

/-- **The defect.** On the reading `oneTerm` the budgerigar is no 'životinja' by tač. 63 and one by tač. 66 with 17, so no meaning satisfies the definitions. -/
theorem defect : DefinitionUnsatisfiable (zivotinja .oneTerm) := by
  apply unsatisfiable_of
  intro m hm
  have h1 : m .zivotinja papagaj = false := congrFun (hm (def63 .oneTerm) (by simp [zivotinja])) papagaj
  have h2 : m .kucneZivotinje papagaj = ((true || m .zivotinja papagaj) && true) := congrFun (hm def17 (by simp [zivotinja])) papagaj
  have h3 : m .zivotinja papagaj =
      (m .kucneZivotinje papagaj || m .divljac papagaj || m .gajenaDivljac papagaj || m .zivotinja papagaj) :=
    congrFun (hm (def66 .oneTerm) (by simp [zivotinja])) papagaj
  rw [h2, h1] at h3
  simp at h3

/-- It does not hang on pets: the pheasant gives the same contradiction through tač. 5. -/
theorem defect_game (m : Term → Bice → Bool) (hm : (zivotinja .oneTerm).Satisfied m) : False := by
  have h1 : m .zivotinja fazan = false := congrFun (hm (def63 .oneTerm) (by simp [zivotinja])) fazan
  have h2 : m .divljac fazan = true := congrFun (hm def5 (by simp [zivotinja])) fazan
  have h3 : m .zivotinja fazan =
      (m .kucneZivotinje fazan || m .divljac fazan || m .gajenaDivljac fazan || m .zivotinja fazan) :=
    congrFun (hm (def66 .oneTerm) (by simp [zivotinja])) fazan
  rw [h2, h1] at h3
  simp at h3

/-! ## The readings not taken -/

/-- Two terms: the singular has the list of tač. 63, the plural the kinds of tač. 66. -/
def twoMeanings : Term → Bice → Bool
  | .zivotinja, x => list63 x
  | .zivotinje, x => ((x.dogCatBirdRodent || list63 x) && x.keptForCompany) || x.game || x.farmedGame || list63 x
  | .kucneZivotinje, x => (x.dogCatBirdRodent || list63 x) && x.keptForCompany
  | .divljac, x => x.game
  | .gajenaDivljac, x => x.farmedGame

theorem twoTerms_satisfiable : ¬ DefinitionUnsatisfiable (zivotinja .twoTerms) :=
  not_unsatisfiable_of_satisfied (m := twoMeanings) (by
    intro d hd
    simp [zivotinja] at hd
    rcases hd with rfl | rfl | rfl | rfl | rfl <;> rfl)

/-- The list of tač. 63 open: a being is an animal by tač. 63, or by one of the kinds tač. 66 names. -/
def openMeaning : Term → Bice → Bool
  | .zivotinja, x => list63 x || (x.dogCatBirdRodent && x.keptForCompany) || x.game || x.farmedGame
  | .zivotinje, x => list63 x || (x.dogCatBirdRodent && x.keptForCompany) || x.game || x.farmedGame
  | .kucneZivotinje, x => (x.dogCatBirdRodent || (list63 x || (x.dogCatBirdRodent && x.keptForCompany) || x.game || x.farmedGame)) && x.keptForCompany
  | .divljac, x => x.game
  | .gajenaDivljac, x => x.farmedGame

theorem openList_satisfiable : ¬ DefinitionUnsatisfiable (zivotinja .openList) :=
  not_unsatisfiable_of_satisfied (m := openMeaning) (by
    intro d hd
    simp [zivotinja] at hd
    rcases hd with rfl | rfl | rfl | rfl | rfl | rfl
    · funext x
      simp only [def63, openMeaning]
      cases list63 x <;> simp
    · funext x
      simp only [def66, plural, openMeaning]
      cases list63 x <;> cases x.dogCatBirdRodent <;> cases x.keptForCompany <;> cases x.game <;> cases x.farmedGame <;> rfl
    all_goals rfl)

end BihLaw.Findings.Bih2854
