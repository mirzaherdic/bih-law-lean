import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0216 (rejected): real servitude not exercised for 10 years (FBiH Zakon o stvarnim pravima čl. 274 st. 1 tač. 4) vs no servitude ends by non-exercise while a device for it stays on the servient land, and a rarely exercised one only after three missed occasions (čl. 269 st. 4, st. 2)

Zakon o stvarnim pravima (FBiH; Službene novine Federacije BiH 66/13, 100/13; not an official consolidated text, the
corpus's consolidation). čl. 17, 218, 269 and 274 are the 66/13 text; 100/13 changed only čl. 370–372. Formalized in
MH-466.

čl. 274 st. 1 (heading 'Prestanak stvarne služnosti'): 'Stvarna služnost prestaje: 1) ako se vlasnik poslužne
nekretnine protivi njenom vršenju, a vlasnik povlasne nekretnine tri uzastopne godine nije vršio svoje pravo, 2) ako
ista osoba postane vlasnik poslužne i povlasne nekretnine, 3) ako propadne povlasna ili poslužna nekretnina,
4) nevršenjem u periodu od 10 godina.'

čl. 269 (heading 'Neizvršavanje', among the articles on the end of every servitude, čl. 265–273): '(1) Pravo služnosti
prestaje zastarom ako se nije izvršavalo kroz dvadeset godina. (2) Pravo služnosti koje se po svojoj naravi može samo
rijetko izvršavati ne prestaje zastarom dok tri puta ne nastupi prilika, u kojoj treba izvršiti njen sadržaj, a
ovlaštenik to ne učini. (3) Pravo služnosti prestaje ako se vlasnik poslužne stvari protivio njegovom izvršavanju, a
ovlaštenik ga zbog toga nije izvršavao neprekidno tri godine. (4) Zastara ne nastupa, niti pravo služnosti prestaje
neizvršavanjem, dok na poslužnoj stvari postoji naprava namijenjena upravo izvršavanju toga prava. (5) Ako je služnost
upisana u zemljišnoj knjizi, ona će prestati tek brisanjem.'

čl. 218 st. 2: 'Vlasnik poslužne stvari ne smije činiti ništa što bi onemogućilo ili bitno otežalo izvršavanje
služnosti'. čl. 17 st. 1: 'Vlasništvo je stvarno pravo, koje vlasniku daje ovlaštenje da slobodno i po svojoj volji
stvar posjeduje, koristi i da s njome raspolaže'.

The decision (the candidate's doubt 1): čl. 269 st. 4, st. 2 and st. 5 are exceptions to čl. 274 st. 1 tač. 4.
* St. 4 says so in its own words. It has two clauses: 'Zastara ne nastupa' (the twenty years of st. 1 do not run) and
  'niti pravo služnosti prestaje neizvršavanjem' (no servitude ends by non-exercise). The second clause would add
  nothing if it meant only the prescription of st. 1; it reaches every way a servitude ends by not being exercised,
  and 'pravo služnosti' covers real servitudes. Ending 'nevršenjem u periodu od 10 godina' (čl. 274 st. 1 tač. 4) is
  ending by non-exercise ('nevršenje' and 'neizvršavanje' name the same thing; čl. 269 is headed 'Neizvršavanje').
* St. 2 qualifies when prescription by non-exercise ends a rarely exercisable servitude. čl. 274 st. 1 tač. 4 is that
  prescription for real servitudes, with a shorter period: ending by a period of non-exercise is what st. 1 calls
  'zastara', and čl. 274 st. 1 restates for real servitudes the grounds of the general articles (its tač. 1 is čl. 269
  st. 3, tač. 2 is čl. 266 st. 1, tač. 3 is čl. 265 st. 1), so tač. 4 is the real-servitude form of čl. 269 st. 1.
  On the other reading, that tač. 4 is not 'zastara', st. 2 does not speak of it at all and the two never meet: either
  way there is no collision.
* čl. 274 is not a closed code that shuts out the general articles: nobody reads its silence as letting a registered
  real servitude end without deletion (čl. 269 st. 5, čl. 273 st. 4), and the same silence cannot shut out st. 4 and
  st. 2. St. 5 is encoded as an exception too, for the same reason.
So čl. 274 st. 1 tač. 4, read with its exceptions, is defeated wherever st. 4 or st. 2 governs, and the pair never
collides (`not_genuine_device`, `not_genuine_rare`). Read without its exceptions, it collides (`literal_collides`), and
that collision would be genuine (`literal_genuine`): the reading, which the text settles, decides the finding.

The bare difference of periods (10 years in čl. 274 st. 1 tač. 4, 20 in čl. 269 st. 1, read as keeping a servitude
until then) is settled by specialis for real servitudes (`settled_st1`).

Modelling choices.
* Situation: an unexercised servitude on a servient immovable, with the facts the provisions test: it is a real
  servitude; the years it has gone unexercised; a device meant for exercising it is on the servient thing; it can by
  its nature be exercised only rarely, and how many occasions to exercise it passed unused; it is registered in the
  land register. Other grounds of ending (protest and three years, merger, loss of the thing, renunciation, lapse of
  time or condition, abolition) are not in issue and are left out of the situation type, for every norm alike.
* Conduct: what the owner of the servient thing does: something that makes the exercise impossible or substantially
  harder (removing the device, building over the way), or not. While the servitude exists čl. 218 st. 2 forbids the
  first; once it has ended the owner may do it as owner (čl. 17 st. 1). So the end of the servitude is a permission to
  the owner, its continuance a prohibition, as the candidate recorded the pair (`permission_conflict`).
-/

namespace BihLaw.Findings.Bih0216

/-- An unexercised servitude on a servient immovable. -/
structure Servitude where
  /-- It is a real servitude ('stvarna služnost'), held by the owner of a dominant immovable. -/
  real : Bool
  /-- Whole years for which it has not been exercised. -/
  yearsUnexercised : Nat
  /-- A device meant for exercising that very right is on the servient thing ('na poslužnoj stvari postoji naprava
  namijenjena upravo izvršavanju toga prava'). -/
  device : Bool
  /-- By its nature it can be exercised only rarely ('koje se po svojoj naravi može samo rijetko izvršavati'). -/
  rarelyExercisable : Bool
  /-- How many occasions to exercise it passed with the holder not doing so. -/
  missedOccasions : Nat
  /-- It is registered in the land register. -/
  registered : Bool
  deriving Repr

/-- What the owner of the servient thing does. -/
inductive Conduct where
  /-- Something that would make the exercise of the servitude impossible or substantially harder (digging out the
  pipes laid for it). -/
  | hinder
  /-- Nothing of the kind. -/
  | respect
  deriving Repr, DecidableEq

def act : String := "Zakon o stvarnim pravima"

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act, gazette := "Službene novine Federacije BiH 66/13, 100/13", article }

/-- čl. 269 st. 4: "Zastara ne nastupa, niti pravo služnosti prestaje neizvršavanjem, dok na poslužnoj stvari postoji
naprava namijenjena upravo izvršavanju toga prava." -/
def deviceException : Exception Servitude := { source := src "čl. 269 st. 4", holds := fun s => s.device = true }

/-- čl. 269 st. 2: "Pravo služnosti koje se po svojoj naravi može samo rijetko izvršavati ne prestaje zastarom dok tri
puta ne nastupi prilika, u kojoj treba izvršiti njen sadržaj, a ovlaštenik to ne učini." -/
def rareException : Exception Servitude :=
  { source := src "čl. 269 st. 2", holds := fun s => s.rarelyExercisable = true ∧ s.missedOccasions < 3 }

/-- čl. 269 st. 5: "Ako je služnost upisana u zemljišnoj knjizi, ona će prestati tek brisanjem." -/
def registeredException : Exception Servitude :=
  { source := src "čl. 269 st. 5", holds := fun s => s.registered = true }

/-- čl. 274 st. 1 tač. 4: "Stvarna služnost prestaje: … 4) nevršenjem u periodu od 10 godina.", with čl. 17 st. 1
(the owner uses his thing freely once the burden is gone).

Conditions encoded: a real servitude; not exercised for 10 years. Exceptions: čl. 269 st. 4 (a device), st. 2 (a rarely
exercisable servitude with fewer than three missed occasions), st. 5 (registered: it ends only on deletion). Allows: the
owner of the servient thing to do what would hinder the exercise. -/
def endsAfterTen : Norm Servitude Conduct :=
  { source := src "čl. 274 st. 1 tač. 4"
    scope := fun s => s.real = true ∧ 10 ≤ s.yearsUnexercised
    exceptions := [deviceException, rareException, registeredException]
    deontic := .permission fun _ c => c = .hinder }

/-- čl. 269 st. 4 with čl. 218 st. 2 ("Vlasnik poslužne stvari ne smije činiti ništa što bi onemogućilo ili bitno
otežalo izvršavanje služnosti"): while the device is on the servient thing the servitude does not end by non-exercise,
so the owner may not hinder its exercise.

Conditions encoded: a device meant for exercising the right is on the servient thing. Compliant: not hindering. -/
def deviceKeeps : Norm Servitude Conduct :=
  { source := src "čl. 269 st. 4"
    scope := fun s => s.device = true
    deontic := .duty fun _ c => c = .respect }

/-- čl. 269 st. 2 with čl. 218 st. 2: a rarely exercisable servitude does not end by prescription before three occasions
have passed unused, so the owner may not hinder its exercise.

Conditions encoded: rarely exercisable by its nature; fewer than three occasions missed. Compliant: not hindering. -/
def rareKeeps : Norm Servitude Conduct :=
  { source := src "čl. 269 st. 2"
    scope := fun s => s.rarelyExercisable = true ∧ s.missedOccasions < 3
    deontic := .duty fun _ c => c = .respect }

/-- Wherever čl. 269 st. 4 governs, čl. 274 st. 1 tač. 4 is defeated by it: no collision, so no genuine conflict, in
any situation. -/
theorem not_genuine_device : ∀ s, ¬ GenuineConflictAt endsAfterTen deviceKeeps s := by
  intro s hg
  exact not_collide_of_defeated_left ⟨deviceException, List.Mem.head _, hg.1.2.1.1⟩ hg.1

/-- Wherever čl. 269 st. 2 governs, čl. 274 st. 1 tač. 4 is defeated by it. -/
theorem not_genuine_rare : ∀ s, ¬ GenuineConflictAt endsAfterTen rareKeeps s := by
  intro s hg
  exact not_collide_of_defeated_left
    ⟨rareException, List.Mem.tail _ (List.Mem.head _), hg.1.2.1.1⟩ hg.1

/-- Both partners of the finding at once: the theorem the rejection names. -/
theorem not_genuine :
    (∀ s, ¬ GenuineConflictAt endsAfterTen deviceKeeps s) ∧ (∀ s, ¬ GenuineConflictAt endsAfterTen rareKeeps s) :=
  ⟨not_genuine_device, not_genuine_rare⟩

/-! ### The candidate's reading: čl. 274 st. 1 tač. 4 without exceptions -/

/-- čl. 274 st. 1 tač. 4 read as a closed rule for real servitudes, the general articles not reaching it. -/
def endsAfterTenLiteral : Norm Servitude Conduct := { endsAfterTen with exceptions := [] }

/-- The candidate's first witness: an unregistered water-pipe servitude acquired by prescription, the pipes still in
the servient parcel, no water drawn for twelve years. -/
def witnessPipes : Servitude :=
  { real := true, yearsUnexercised := 12, device := true, rarelyExercisable := false, missedOccasions := 0,
    registered := false }

/-- The candidate's second witness: an unregistered right to haul timber across the servient parcel, needed only when
the forest is felled, unexercised for eleven years in which no felling took place. -/
def witnessTimber : Servitude :=
  { real := true, yearsUnexercised := 11, device := false, rarelyExercisable := true, missedOccasions := 0,
    registered := false }

theorem literal_collides : Collide endsAfterTenLiteral deviceKeeps witnessPipes :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩, Norm.applies_of_no_exceptions rfl rfl,
    ⟨.hinder, rfl, fun h => Conduct.noConfusion h⟩⟩

/-- On that reading the collision would be genuine: one act, and the conditions cross (a real servitude unused for
10 years without a device; a device on the land of a servitude unused for a year). -/
theorem literal_genuine : GenuineConflictAt endsAfterTenLiteral deviceKeeps witnessPipes := by
  refine ⟨literal_collides, unsettled_within_act_of_incomparable rfl ?_ ?_
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩
  · exact not_moreSpecific_of (t := { witnessPipes with device := false }) ⟨rfl, by decide⟩
      (fun h => Bool.noConfusion h)
  · exact not_moreSpecific_of (t := { witnessPipes with yearsUnexercised := 1 }) rfl
      (fun h => by have := h.2; simp at this)

theorem literal_collides_rare : Collide endsAfterTenLiteral rareKeeps witnessTimber :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩,
    ⟨.hinder, rfl, fun h => Conduct.noConfusion h⟩⟩

/-- With the exceptions the act writes, the same witnesses fall outside čl. 274 st. 1 tač. 4. -/
theorem witnesses_defeated : endsAfterTen.Defeated witnessPipes ∧ endsAfterTen.Defeated witnessTimber :=
  ⟨⟨deviceException, List.Mem.head _, rfl⟩,
    ⟨rareException, List.Mem.tail _ (List.Mem.head _), ⟨rfl, by decide⟩⟩⟩

/-! ### Ten years against twenty -/

/-- čl. 269 st. 1: "Pravo služnosti prestaje zastarom ako se nije izvršavalo kroz dvadeset godina.", read (as the
candidate notes, beyond its words) as keeping every servitude until twenty years of non-exercise have passed: before
then the owner may not hinder its exercise.

Conditions encoded: an unexercised servitude of any kind. Compliant: not hindering, unless twenty years have passed. -/
def twentyYears : Norm Servitude Conduct :=
  { source := src "čl. 269 st. 1"
    scope := fun _ => True
    deontic := .duty fun s c => c = .respect ∨ 20 ≤ s.yearsUnexercised }

/-- čl. 274 st. 1 tač. 4 is the special rule for real servitudes (its conditions are strictly narrower than those of
čl. 269 st. 1, one act, no clause on priority): the 10-against-20-years difference is settled. -/
theorem settled_st1 : Settled endsAfterTen twentyYears :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ _ => trivial, ⟨{ witnessPipes with real := false }, trivial, fun h => Bool.noConfusion h.1⟩⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih0216
