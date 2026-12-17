import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0227: court action against the exposure decision within 30 days: the commission enters the person registered in the public records (RS cadastre rulebook čl. 51 st. 5) vs continues establishing the cadastre with only a note of the litigation added (Zakon o premjeru i katastru RS čl. 87 st. 4)

Zakon o premjeru i katastru Republike Srpske (Službeni glasnik Republike Srpske 6/12, 110/16, 22/18 (Odluka Ustavnog
suda), 62/18, 95/19 (Odluka Ustavnog suda), 90/23; not an official consolidated text, the corpus's consolidation).
čl. 87 st. 4 is the 110/16 text; 90/23 completed st. 3 with the words 'protiv lica kome su utvrđena prava rješenjem iz
člana 86. ovog zakona'. čl. 86 is the 6/12 text.

Правилник о начину оснивања и одржавања катастра непокретности Републике Српске (Službeni glasnik Republike Srpske
11/14, 25/14, 31/15), made under the law's čl. 179 tač. ž; čl. 51 is the 25/14 text (25/14 replaced the article).
Formalized in MH-466.

Law čl. 86: '(1) Na osnovu činjenica utvrđenih u postupku izlaganja podataka, komisija donosi rješenje, koje sadrži
podatke o nepokretnostima, označenje prava na nepokretnosti i nosilaca tih prava, … (2) Privremeni list nepokretnosti
sa podacima o nepokretnostima i pravima na nepokretnostima sastavni je dio rješenja iz stava 1. ovog člana.'
čl. 87 st. 3: 'U pogledu utvrđivanja prava na nepokretnostima može se u roku od 30 dana od dana prijema rješenja
pokrenuti parnični ili vanparnični postupak kod nadležnog suda protiv lica kome su utvrđena prava rješenjem iz člana
86. ovog zakona.' St. 4: 'U slučaju iz stava 3. ovog člana Komisija nastavlja postupak osnivanja katastra
nepokretnosti, s tim što će se u V list privremenog lista nepokretnosti upisati zabilježba parničnog, odnosno
vanparničnog postupka.'

Rulebook čl. 51 st. 5: 'Уколико се покрене судски поступак у складу са чланом 87. став 3. Закона, Комисија ће
прекинути поступак утврђивања права на непокретности, с тим што ће основати катастар непокретности тако што ће у
привремени лист непокретности уписати право у корист лица које је уписано у јавним евиденцијама у којима се уписују
стварна права на непокретностима, о чему се по службеној дужности врши забиљежба у В листу привременог листа
непокретности.'

Modelling choices.
* Situation: the exposure commission has decided under law čl. 86 and determined a person as holder of a right in the
  temporary property sheet, and within 30 days a court action under čl. 87 st. 3 is brought against that person. The
  persons are numbered: who the decision names, and who is registered in the public records of real rights (the land
  register).
* Conduct: the person the commission enters (keeps entered) as holder of the right in the temporary property sheet on
  which the cadastre is established. The note of the litigation in sheet V is the same in both texts and is not
  modelled; both texts also go on establishing the cadastre ('nastavlja postupak osnivanja' / 'ће основати катастар'),
  so the rulebook's 'прекинути поступак утврђивања права' is not what the clash rests on.
* Reading of the law (the candidate's doubt 1): čl. 87 st. 4 does not name the person in words. It says the commission
  continues 'with' one change, the note ('s tim što će se … upisati zabilježba'); the temporary sheet is part of the
  decision (čl. 86 st. 2), which names the holders, and the action is brought against the person the decision
  determined (st. 3, 90/23). The law prescribes the registered-person entry only where a dispute was already pending
  before the exposure (čl. 85 st. 3), which the rulebook copies in its čl. 51 st. 4. So under the law the person the
  decision determined stays entered, with the note. This reading is the finding's; it is written into the law norm's
  compliance and stated in the explanation.
* No priority clause: neither provision yields to the other. Law čl. 179a st. 2 (110/16) keeps earlier bylaws only
  'ukoliko nisu u suprotnosti sa ovim zakonom', and 90/23 čl. 179v st. 3 keeps existing bylaws in application 'do
  usklađivanja'; neither lets the bylaw prevail over the law, and the second keeps the rulebook governing.
-/

namespace BihLaw.Findings.Bih0227

/-- The case after the commission's decision determining rights at the exposure. -/
structure Case where
  /-- The commission decided under law čl. 86, determining the holders of rights in the temporary property sheet. -/
  decided : Bool
  /-- Within 30 days of receiving the decision a court action on the determination of rights was brought against the
  person the decision determined (law čl. 87 st. 3; rulebook 'Уколико се покрене судски поступак у складу са чланом
  87. став 3. Закона'). -/
  actionUnderSt3 : Bool
  /-- The person the decision determined as holder of the right. -/
  determined : Nat
  /-- The person registered as holder in the public records of real rights (the land register). -/
  registered : Nat
  deriving Repr

def lawSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o premjeru i katastru Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 6/12, 110/16, 22/18 (Odluka Ustavnog suda), 62/18, 95/19 (Odluka Ustavnog suda), 90/23",
    article }

def rulebookSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw,
    act := "Правилник о начину оснивања и одржавања катастра непокретности Републике Српске",
    gazette := "Službeni glasnik Republike Srpske 11/14, 25/14, 31/15", article }

/-- The facts both provisions require, read alike in both: a decision under law čl. 86 and an action under čl. 87
st. 3 against it. -/
def suedAfterDecision (c : Case) : Prop := c.decided = true ∧ c.actionUnderSt3 = true

/-- Law čl. 87 st. 4: "U slučaju iz stava 3. ovog člana Komisija nastavlja postupak osnivanja katastra nepokretnosti, s
tim što će se u V list privremenog lista nepokretnosti upisati zabilježba parničnog, odnosno vanparničnog postupka.",
read with st. 3 ("… protiv lica kome su utvrđena prava rješenjem iz člana 86. ovog zakona") and čl. 86 st. 2
("Privremeni list nepokretnosti … sastavni je dio rješenja iz stava 1. ovog člana").

Conditions encoded: a decision under čl. 86; an action under st. 3. Compliant: the person the decision determined is
the holder entered in the temporary sheet (the note is added in both texts). -/
def lawContinues : Norm Case Nat :=
  { source := lawSource "čl. 87 st. 4"
    scope := suedAfterDecision
    deontic := .duty fun c p => p = c.determined }

/-- Rulebook čl. 51 st. 5: "Уколико се покрене судски поступак у складу са чланом 87. став 3. Закона, Комисија ће
прекинути поступак утврђивања права на непокретности, с тим што ће основати катастар непокретности тако што ће у
привремени лист непокретности уписати право у корист лица које је уписано у јавним евиденцијама у којима се уписују
стварна права на непокретностима, …".

Conditions encoded: the same two (the action 'у складу са чланом 87. став 3. Закона' follows the decision of law
čl. 86). Compliant: the person registered in the public records is the holder entered in the temporary sheet. -/
def rulebookRegistered : Norm Case Nat :=
  { source := rulebookSource "čl. 51 st. 5"
    scope := suedAfterDecision
    deontic := .duty fun c p => p = c.registered }

/-- Witness: the land register shows B (person 2) as owner; on a contract and the possession on the ground (law čl. 84
st. 1 tač. b, st. 3) the commission determines A (person 1) as owner, and B sues A within 30 days. -/
def witness : Case := { decided := true, actionUnderSt3 := true, determined := 1, registered := 2 }

theorem collide : Collide rulebookRegistered lawContinues witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    fun p ⟨h₁, h₂⟩ => by
      have h₁ : p = 2 := h₁
      have h₂ : p = 1 := h₂
      omega⟩

/-- The norms collide exactly where an action follows a decision that determined someone other than the registered
holder. -/
theorem collide_iff (c : Case) :
    Collide rulebookRegistered lawContinues c ↔ suedAfterDecision c ∧ c.determined ≠ c.registered := by
  constructor
  · intro ⟨⟨h, _⟩, _, hc⟩
    refine ⟨h, fun he => hc c.registered ⟨rfl, ?_⟩⟩
    show c.registered = c.determined
    exact he.symm
  · intro ⟨h, hne⟩
    exact ⟨Norm.applies_of_no_exceptions rfl h, Norm.applies_of_no_exceptions rfl h,
      fun p ⟨h₁, h₂⟩ => by
        have h₁ : p = c.registered := h₁
        have h₂ : p = c.determined := h₂
        exact hne (h₂.symm.trans h₁)⟩

/-- The witness in words: the land register shows B as owner of a house. At the exposure the commission finds, on a
contract of sale and the possession on the ground, that A is the owner, and its decision under law čl. 86, with the
temporary property sheet as part of it, names A. Within 30 days B sues A to establish his ownership (čl. 87 st. 3).
Under law čl. 87 st. 4 the commission goes on establishing the cadastre with A entered and a note of the litigation
added. Under rulebook čl. 51 st. 5 it suspends the determination of rights and enters B, the registered owner, with the
note. The sheet names one holder of the right, so no entry honours both. The rulebook is a bylaw of the law; neither
yields to the other, and specialis and posterior do not reach across ranks: the collision is genuine. -/
theorem conflict : GenuineConflict rulebookRegistered lawContinues :=
  ⟨witness, collide, unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- *Lex superior* decides which to apply: the law over the rulebook, wherever both govern. -/
theorem law_prevails (c : Case) (ha : lawContinues.applies c) (hb : rulebookRegistered.applies c) :
    Prevails lawContinues rulebookRegistered c :=
  (superior_beats_posterior (a := lawContinues) (b := rulebookRegistered) rfl (by decide)
    (fun h => h) (fun h => h) ha hb).2

/-- Control: where the decision determined the registered holder, both texts enter the same person and nothing
collides. -/
theorem no_collision_same_person (c : Case) (h : c.determined = c.registered) :
    ¬ Collide rulebookRegistered lawContinues c :=
  fun hc => ((collide_iff c).1 hc).2 h

end BihLaw.Findings.Bih0227
