import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3583: supplying a vehicle or other means for a terrorist act: one to ten years (čl. 201 st. 4) vs at least three years (čl. 202 st. 1)

Krivični zakon Bosne i Hercegovine (Službeni glasnik BiH 3/03, 32/03 (ispr.), 37/03, 54/04, 61/04, 30/05, 53/06, 55/06, 32/07, 8/10, 47/14, 22/15, 40/15, 35/18, 46/21, 31/23, 47/23; 37/03 with every
amending act applied in corpus/, no official consolidated text). Formalized in MH-2454.

The law:
* čl. 201 st. 4 (added by 8/10): 'Ko nabavi ili pripremi sredstvo ili ukloni prepreku ili preduzme neku drugu radnju kojom stvori uslove za izvršenje krivičnog djela iz stava (1) ovog člana kaznit će se
  kaznom zatvora od jedne do deset godina.'
* čl. 202 st. 1 (text of 22/15): 'Ko na bilo koji način, neposredno ili posredno, dâ, prikupi ili na drugi način osigura sredstva s ciljem njihove upotrebe ili znajući da će biti upotrijebljena, u cjelini
  ili djelimično, za izvršenje nekog od krivičnih djela iz čl. 191. …, 201. (Terorizam), … ili svakog drugog krivičnog djela koje može prouzrokovati smrt ili težu tjelesnu povredu civila …, kada je svrha
  takvog djela … zastrašivanje stanovništva ili prisiljavanje organa vlasti …, bez obzira na to da li su terorističke aktivnosti izvršene …, kaznit će se kaznom zatvora od najmanje tri godine.'
* čl. 202 st. 4: means are 'sredstva svake vrste, bilo da se sastoje u stvarima ili pravima, bilo materijalna ili nematerijalna, pokretna ili nepokretna'. So a vehicle is one, not only money.

Modelling choices.
* **No weapons or explosives.** 'Sticanje, prevoz, snabdijevanje … oružja, eksploziva' is itself a terrorist act (čl. 201 st. 5 tač. f), so a supplier who shares the aim of st. 1 would fall under st. 1, at
  least five years, and not under st. 4. The situation type leaves weapons and explosives out; the witness supplies a van.
* **The attack was not carried out.** Whoever supplies means for an attack that follows may be punished for aiding it. That is left out of the situation type too.
* One offence described twice (`docs/method/conflicts.md`, "Two penalty bands for one act"): the same person, the same handing over of the same thing for the same attack, the same danger. Were they two,
  čl. 53 st. 1 would have a sentence determined for each and nothing would collide (`no_collision_if_two`).
* **Which rule is the narrower one is open**, and the finding turns on it.
  - *Compared whole, the conditions cross* (reading taken, `conflict`). Čl. 201 st. 4 closes its list with 'neku drugu radnju kojom stvori uslove', čl. 202 st. 1 its list with 'svakog drugog krivičnog djela …
    kada je svrha … zastrašivanje': each is a class. Čl. 201 st. 4 alone covers scouting the place or a tool made for one's own use, čl. 202 alone money for a hostage-taking.
  - *If the offences of čl. 202 were compared one by one*, giving means for the offence of čl. 201 would be one way of creating the conditions for it, čl. 202 the narrower rule, and it would prevail:
    `settled_if_offences_one_by_one`. The text of 22/15 names čl. 201 expressly, which speaks for this reading.
  The act has no clause on the two articles.
* Conduct: the prison sentence, in months; prison lasts at most 20 years (čl. 42 st. 1). A band bounds the court and leaves the choice within it (čl. 48 st. 1: 'Sud će učiniocu krivičnog djela odmjeriti kaznu u
  granicama koje su zakonom propisane za to krivično djelo'): one band is the permission to choose within it, the other the duty to stay within it.
* Mitigation (čl. 49, 50) lowers a floor and never lifts a ceiling: the main witness sentence is above a ceiling. The case below the floor (`conflict_below_floor`) is one without mitigating circumstances.
-/

namespace BihLaw.Findings.Bih3583

def kzSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Krivični zakon Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 3/03, 32/03 (ispr.), 37/03, 54/04, 61/04, 30/05, 53/06, 55/06, 32/07, 8/10, 47/14, 22/15, 40/15, 35/18, 46/21, 31/23, 47/23", article }

/-- Conduct: the prison sentence determined for the act. -/
structure Punishment where
  months : Nat

/-- 'Kaznom zatvora od … do …', in months. -/
def prison (lo hi : Nat) (p : Punishment) : Prop := lo ≤ p.months ∧ p.months ≤ hi

/-- The offence the act prepares or the means are for. -/
inductive Target where
  /-- Terrorism, čl. 201 st. 1. -/
  | terrorism
  /-- Another offence of čl. 202 st. 1: a listed one, or any other of that kind. -/
  | otherListed
  deriving DecidableEq

/-- An intentional act before an attack that is then not carried out, without weapons or explosives and without mitigating circumstances (see above). -/
structure Case where
  target : Target
  /-- Procures or prepares a tool, removes an obstacle or does another act that creates the conditions for the offence (čl. 201 st. 4). -/
  createsConditions : Bool
  /-- Gives, collects or otherwise secures means of any kind, for that use or knowing of it (čl. 202 st. 1, 4). -/
  suppliesMeans : Bool

/-- Čl. 202 st. 1 (quoted above): the court may impose three to twenty years. -/
def financing : Norm Case Punishment :=
  { source := kzSource "čl. 202 st. 1"
    scope := fun s => s.suppliesMeans = true
    deontic := .permission fun _ p => prison 36 240 p }

/-- Čl. 201 st. 4 (quoted above): the court must stay within one to ten years. -/
def preparation : Norm Case Punishment :=
  { source := kzSource "čl. 201 st. 4"
    scope := fun s => s.target = .terrorism ∧ s.createsConditions = true
    deontic := .duty fun _ p => prison 12 120 p }

/-- A van handed over for an attack that the police then prevent. -/
def van : Case := { target := .terrorism, createsConditions := true, suppliesMeans := true }

/-- Scouting the place of the attack: čl. 201 st. 4 only. -/
def scouting : Case := { van with suppliesMeans := false }

/-- Money given for a hostage-taking (čl. 191): čl. 202 only. -/
def hostageMoney : Case := { target := .otherListed, createsConditions := true, suppliesMeans := true }

theorem unsettled : ¬ Settled financing preparation ∧ ¬ Settled preparation financing :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := hostageMoney) rfl (fun h => Target.noConfusion h.1))
    (not_moreSpecific_of (t := scouting) ⟨rfl, rfl⟩ (fun h => Bool.noConfusion h))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The witness in words: a person buys a van and hands it to others, knowing that they will drive it into a crowd to intimidate the population; the police stop the attack. The van creates the conditions for
the offence of čl. 201 st. 1, and is a means given for it. Twelve years are allowed by čl. 202 st. 1 and above the ceiling of čl. 201 st. 4. -/
theorem conflict : GenuineConflict financing preparation :=
  ⟨van, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, ⟨144⟩, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩, unsettled⟩

/-! ## The other way round: two years -/

/-- Čl. 201 st. 4 as the permission. -/
def preparationAllows : Norm Case Punishment := { preparation with deontic := .permission fun _ p => prison 12 120 p }

/-- Čl. 202 st. 1 as the duty. -/
def financingBinds : Norm Case Punishment := { financing with deontic := .duty fun _ p => prison 36 240 p }

/-- Two years are allowed by čl. 201 st. 4 and below the floor of čl. 202 st. 1. -/
theorem conflict_below_floor : GenuineConflict preparationAllows financingBinds :=
  ⟨van, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl rfl, ⟨24⟩, ⟨by decide, by decide⟩, fun h => absurd h.1 (by decide)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := scouting) ⟨rfl, rfl⟩ (fun h => Bool.noConfusion h))
      (not_moreSpecific_of (t := hostageMoney) rfl (fun h => Target.noConfusion h.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## The other comparison: the offences of čl. 202 one by one -/

/-- Čl. 202 st. 1 cut down to means for terrorism, every supply of which is taken to create the conditions for it. -/
def financingOfTerrorism : Norm Case Punishment :=
  { financing with scope := fun s => s.suppliesMeans = true ∧ s.target = .terrorism ∧ s.createsConditions = true }

/-- Then čl. 202 is the narrower rule and prevails: no defect. -/
theorem settled_if_offences_one_by_one : Settled financingOfTerrorism preparation :=
  settled_specialis_within_act rfl rfl rfl ⟨fun _ h => h.2, scouting, ⟨rfl, rfl⟩, fun h => Bool.noConfusion h.1⟩ (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-! ## Were they two offences

Čl. 53 st. 1: 'Ako je počinilac jednom radnjom ili s više radnji počinio više krivičnih djela za koja mu se istovremeno sudi, sud će prvo utvrditi kazne za svako od tih krivičnih djela …'. -/

/-- A sentence determined for one of two offences: `first` tells whether it is the one for čl. 202. -/
structure Fixing where
  first : Bool
  punishment : Punishment

/-- Čl. 202 st. 1, bounding only the sentence for its own offence. -/
def firstIfTwo : Norm Case Fixing :=
  { source := financing.source
    scope := financing.scope
    deontic := .permission fun _ f => f.first = true ∧ prison 36 240 f.punishment }

/-- Čl. 201 st. 4, bounding only the sentence for its own offence. -/
def secondIfTwo : Norm Case Fixing :=
  { source := preparation.source
    scope := preparation.scope
    deontic := .duty fun _ f => f.first = false → prison 12 120 f.punishment }

/-- On the reading not taken nothing collides. -/
theorem no_collision_if_two (s : Case) : ¬ Collide firstIfTwo secondIfTwo s := by
  intro ⟨_, _, _, ⟨h, _⟩, hn⟩
  exact hn fun h' => Bool.noConfusion (h.symm.trans h')

end BihLaw.Findings.Bih3583
