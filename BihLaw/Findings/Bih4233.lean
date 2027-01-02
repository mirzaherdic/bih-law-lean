import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-4233: firearms against a prisoner who resists and breaks the house rules: allowed (house rules of the prison in Sarajevo čl. 80 st. 1) vs only in five listed cases and as the last means (FBiH law on the execution of sanctions čl. 145 st. 1, 2)

Formalized in MH-3683. Bylaw: Pravilnik o kućnom redu Kazneno popravnog zavoda poluotvorenog tipa Sarajevo (broj 01-02-275-3/24 of 4. 10. 2024).
Law: Zakon o izvršenju krivičnih sankcija u FBiH (44/98, 42/99, 12/09, 42/11, 39/24); čl. 144 and 145 are of 44/98.

* House rules čl. 80 st. 1: 'Pripadnici Službe osiguranja mogu upotrijebiti fizičku snagu prema osuđenim osobama, gumena palica, hemijska
  sredstva i vatreno oružje, radi savladavanja otpora osuđenih osoba koja narušavaju odredbe Pravilnika o kućnom redu …, zakona i drugih propisa …'
* st. 2, second sentence: 'Bliže odredbe o upotrebi sredstava prinude regulisana su Pravilnikom o načinu vršenja službe osiguranja, …' (not in `corpus/`)
* Law čl. 144: 'Sredstva prinude stražar može upotrijebiti samo kada je to neophodno da se spriječi bjekstvo, fizički napad …, nanošenje povrede
  drugoj osobi, otpor osuđene osobe prema zakonitom postupanju službene osobe, samopovrijeđivanje ili prouzrokovanje materijalne štete …'
* čl. 145 st. 1: 'Pri vršenju službenih poslova iz člana 144. ovog zakona stražari mogu upotrijebiti vatreno oružje samo ako drugačije ne mogu: 1) da
  zaštite život ljudi; 2) da odbiju neposredni napad kojim se ugrožava njihov život ili život službenih osoba; 3) da odbiju napad na objekat koji
  osiguravaju; 4) da spriječe bjekstvo … iz ustanove … zatvorenog tipa ili iz posebnog odjeljenja zatvorenog tipa; 5) da spriječe bjekstvo osuđene
  osobe koju sprovode ili osiguravaju.'
* st. 2: '… samo ako upotrebom fizičke snage, gumene palice ili drugih sredstava prinude … ne mogu osigurati izvršenje službenog zadatka.'

**Does the law leave this to house rules?** No. Čl. 100 st. 1 lists 'održavanja reda i discipline' among their subjects, for the prisoners' life; the
use of force by guards has its own chapter, and čl. 145 says 'samo'.

**Readings.** `.asWritten`: the resistance is the whole condition, for each means listed. `.withinLaw`: the sentence only names the means, and
the law's conditions (or those of the rulebook st. 2 names) go with the firearm; then nothing collides (`no_collision_within_law`).
Against it: st. 1 states a condition of its own, wider than the law's, and does not refer to the law for it; st. 2 speaks of 'bliže' rules.

**Priority.** A law and a bylaw issued under it (čl. 100): no reconciling rule reaches across ranks; the law is the norm to apply (`law_prevails`).
-/

namespace BihLaw.Findings.Bih4233

structure Incident where
  /-- 'otpor': the prisoner resists the lawful conduct of an official. -/
  resists : Bool
  /-- The prisoner breaks the house rules, the law or a regulation. -/
  breaksRules : Bool
  /-- čl. 145 st. 1 tač. 1: a life has to be protected. -/
  lifeInDanger : Bool
  /-- tač. 2: a direct attack endangers the life of guards or officials. -/
  attackOnOfficials : Bool
  /-- tač. 3: an attack on the guarded object. -/
  attackOnObject : Bool
  /-- tač. 4: an escape from a closed prison or a closed section. -/
  escapeFromClosed : Bool
  /-- tač. 5: an escape of a prisoner being escorted or guarded. -/
  escapeUnderGuard : Bool
  /-- st. 2 (and 'samo ako drugačije ne mogu'): force, the baton or other means are enough for the task. -/
  milderMeansSuffice : Bool
  /-- The other purposes of čl. 144: an attack on others, an injury, self-harm, damage. -/
  otherPurpose144 : Bool
  deriving Repr

inductive Means where
  | physicalForce
  | baton
  | chemical
  | firearm
  deriving DecidableEq, Repr

inductive Reading where
  | asWritten
  | withinLaw
  deriving DecidableEq, Repr

/-- One of the five cases of čl. 145 st. 1. -/
def FiveCases (s : Incident) : Prop :=
  s.lifeInDanger = true ∨ s.attackOnOfficials = true ∨ s.attackOnObject = true ∨ s.escapeFromClosed = true ∨ s.escapeUnderGuard = true

/-- What čl. 145 asks for before a firearm is used. -/
def LawAllowsFirearm (s : Incident) : Prop := FiveCases s ∧ s.milderMeansSuffice = false

/-- House rules čl. 80 st. 1. Conditions: a prisoner who resists and breaks the rules. -/
def houseRules (r : Reading) : Norm Incident Means :=
  { source := { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o kućnom redu Kazneno popravnog zavoda poluotvorenog tipa Sarajevo",
                gazette := "not in the gazette: broj 01-02-275-3/24 of 4. 10. 2024", article := "čl. 80 st. 1" }
    scope := fun s => s.resists = true ∧ s.breaksRules = true
    deontic := .permission fun s m => m = .firearm → r = .withinLaw → LawAllowsFirearm s }

/-- Law čl. 145 st. 1 and 2. Condition: official tasks of čl. 144 (an escape, an attack, an injury, resistance, self-harm, damage). A firearm only in the
five cases and only when milder means are not enough. It says nothing on the other means. -/
def law : Norm Incident Means :=
  { source := { jurisdiction := .fbih, rank := .law, act := "Zakon o izvršenju krivičnih sankcija u Federaciji Bosne i Hercegovine",
                gazette := "Službene novine Federacije BiH 44/98, 42/99 (ispr.), 12/09, 42/11, 39/24", article := "čl. 145 st. 1, 2" }
    enacted := 19981201
    scope := fun s => s.resists = true ∨ FiveCases s ∨ s.otherPurpose144 = true
    deontic := .duty fun s m => m = .firearm → LawAllowsFirearm s }

/-- A prisoner holds on to the bed and will not leave the dormitory at the time the house rules set. Nobody is attacked, nobody escapes, and two
guards can lead the prisoner out. -/
def witness : Incident :=
  { resists := true, breaksRules := true, lifeInDanger := false, attackOnOfficials := false, attackOnObject := false,
    escapeFromClosed := false, escapeUnderGuard := false, milderMeansSuffice := true, otherPurpose144 := false }

/-- Wherever a rule-breaking prisoner resists and čl. 145 does not allow the firearm, the house rules do. -/
theorem collide_of {s : Incident} (hr : s.resists = true) (hb : s.breaksRules = true) (hn : ¬ LawAllowsFirearm s) :
    Collide (houseRules .asWritten) law s :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨hr, hb⟩, Norm.applies_of_no_exceptions rfl (Or.inl hr), .firearm,
    fun _ h => Reading.noConfusion h, fun h => hn (h rfl)⟩

theorem unsettled (r : Reading) : ¬ Settled (houseRules r) law ∧ ¬ Settled law (houseRules r) :=
  unsettled_of_rank_ne (by simp [houseRules, law]) (fun h => h) (fun h => h)

/-- The house rules allow a firearm against the witness's plain resistance; the law forbids it. -/
theorem conflict : GenuineConflict (houseRules .asWritten) law :=
  ⟨witness, collide_of rfl rfl (fun h => Bool.noConfusion h.2), unsettled _⟩

/-- st. 1 alone is enough: outside the five cases the pair collides also where milder means have failed. -/
theorem genuine_outside_five_cases {s : Incident} (hr : s.resists = true) (hb : s.breaksRules = true) (h5 : ¬ FiveCases s) :
    GenuineConflictAt (houseRules .asWritten) law s :=
  ⟨collide_of hr hb (fun h => h5 h.1), unsettled _⟩

/-- st. 2 alone is enough: where milder means would do, the pair collides also in one of the five cases. -/
theorem genuine_if_milder_means_suffice {s : Incident} (hr : s.resists = true) (hb : s.breaksRules = true)
    (hm : s.milderMeansSuffice = true) : GenuineConflictAt (houseRules .asWritten) law s :=
  ⟨collide_of hr hb (fun h => Bool.noConfusion (hm.symm.trans h.2)), unsettled _⟩

/-- *Lex superior*: the law is the norm to apply. -/
theorem law_prevails : Prevails law (houseRules .asWritten) witness :=
  (superior_beats_posterior (a := law) (b := houseRules .asWritten) (s := witness) rfl (by decide) (fun h => h) (fun h => h)
    (Norm.applies_of_no_exceptions rfl (Or.inl rfl)) (Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩)).2

/-- Control, the reading not taken: the law's conditions, or a rulebook that repeats them, go with the firearm in čl. 80 too. -/
theorem no_collision_within_law (s : Incident) : ¬ Collide (houseRules .withinLaw) law s :=
  fun ⟨_, _, _, hp, hn⟩ => hn fun hm => hp hm rfl

/-- Control: in one of the five cases, with milder means of no use, both allow the firearm. -/
theorem no_collision_where_law_allows (r : Reading) (s : Incident) (h : LawAllowsFirearm s) : ¬ Collide (houseRules r) law s :=
  fun ⟨_, _, _, _, hn⟩ => hn fun _ => h

/-- Control: the claim is about firearms only; force, the baton and chemical means do not meet čl. 145. -/
theorem other_means_comply (s : Incident) (m : Means) (h : m ≠ .firearm) : ∀ d, law.deontic = .duty d → d s m := by
  intro d hd
  cases hd
  exact fun hm => absurd hm h

end BihLaw.Findings.Bih4233
