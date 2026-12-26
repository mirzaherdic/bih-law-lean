import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-2440: supplement of a USK police officer for special working conditions: 30 % of the basic salary (minister's rulebook čl. 5 st. 1) vs 35 % (USK Zakon o policijskim službenicima čl. 87 st. 3)

Formalized in MH-1837.

Pravilnik o radnim mjestima za koja se dodijeljuje trajni dodatak na plaću za posebne uslove rada i visini dodatka izraženog procentualno
(Službeni glasnik Unsko-sanskog kantona 14/14, 11/24; "Rulebook"; 11/24 applied by hand in the corpus):
* čl. 4: 'Za vršenje poslova i zadataka policije … na svim radnim mjestima sistematiziranim Pravilnikom o unutrašnjoj organizaciji na kojima je,
  kao poseban uslov za obavljanje poslova, propisano da ih obavljaju policijski službenici utvrđuje se trajni dodatak na plaću za posebne uslove
  rada.'
* čl. 5 st. 1: 'Dodatak za posebne uslove rada iznosi 30% osnovne plaće policijskog službenika određene za to radno mjesto.'
* čl. 6: 'pored dodatka iz člana 5.' a further 10 % on seven posts.

Zakon o policijskim službenicima Unsko-sanskog kantona (Službeni glasnik Unsko-sanskog kantona 27/24 – prečišćeni tekst; "Law"), čl. 87:
* st. 1: 'Zavisno od rizika, odgovornosti, složenosti ili posebnih radnih uvjeta na određenim radnim mjestima, ministar na prijedlog direktora
  Uprave policije odlučuje o trajnom određenom dodatku za posebne uvjete rada na takvim radnim mjestima.'
* st. 3: 'Dodatak za posebne uvjete rada iznosi 35% od osnovne plaće.' (this figure since 8/24, in force 16. 3. 2024)
* st. 4: 'Policijski službenik raspoređen na poslove i zadatke u Jedinici policije za specijalističku podršku ima pravo na poseban dodatak na
  plaću u iznosu 50% od osnovne plaće.'
* st. 5: 'Uz dodatak iz stava (3) ovog člana, …' a further 10 % for single posts.

**One supplement.** The Rulebook is the minister's decision of čl. 87 st. 1 (čl. 133 st. 1 tač. m orders it; Rulebook čl. 6 cites čl. 87), its čl. 5
st. 2 repeats čl. 87 st. 2, and both take the same base, the basic salary. The posts of čl. 4 are therefore the posts of čl. 87 st. 1.

**Who sets the amount.** Čl. 87 st. 1 lets the minister decide on the supplement and the posts; st. 3 fixes the amount with no range ('iznosi 35%',
not 'do 35%'), so čl. 133 st. 1 tač. m ('i visini dohotka izraženog procentualno') leaves the minister no other figure.

**Priority.**
* The Rulebook is a bylaw under the Law: *lex superior* names the Law and does not settle.
* No clause of the Law makes it give way to the Rulebook, and none of the Rulebook to the Law. Čl. 137 st. 1 ('Danom stupanja na snagu ovog
  Zakona prestaju da važe odredbe zakona i propisa kojima se uređuju pitanja propisana ovim Zakonom') is a clause of the law of 2006 on what it
  found in force on 13. 9. 2006; the Rulebook is of 2014. Čl. 97 st. 2 (the most favourable right) names the Law, a collective agreement and the
  Zakon o radu, no bylaw.
* Read instead as having ended the Rulebook's figure by itself, the amendment of 8/24 would leave no conflict (`not_genuine_if_ended`). This
  reading is not taken: 8/24 does not say so, and the minister changed the Rulebook by 11/24, in force on the same 16. 3. 2024, leaving čl. 5 as it was.

Modelling choices.
* Situation: a police officer on a post of Rulebook čl. 4, paid for work on a day. Conduct: the supplement of čl. 87 st. 3 / čl. 5 st. 1 paid, in
  basis points of the basic salary. The further 10 % (st. 5, čl. 6) is a separate supplement on top of it in both acts and is left out.
* 'Osnovna plaća … određena za to radno mjesto' (Rulebook) and 'osnovna plaća' (Law čl. 86 tač. a: base times the coefficient of the rank) are one
  sum for an officer whose rank is that of the post (Law čl. 69 st. 6); this is a condition of the situation (`rankOfPost`), on both norms alike.
* The support unit: whether its 50 % (st. 4) comes instead of or besides the 35 % is not said. The reading that leaves the smaller conflict is
  taken: st. 4 is an exception of st. 3. The witness is not in the unit.
* The Law's norm has the text in force since 16. 3. 2024 only; what st. 3 said before is not in the corpus.
-/

namespace BihLaw.Findings.Bih2440

open BihLaw BihLaw.Patterns

/-- A police officer of the Uprava policije USK (Law čl. 2 st. 1) paid for work on one day. -/
structure Officer where
  /-- the post is one the Pravilnik o unutrašnjoj organizaciji reserves for police officers (Rulebook čl. 4) -/
  policePost : Bool
  /-- the officer's rank is the rank of the post, so that the two basic salaries are one sum -/
  rankOfPost : Bool
  /-- assigned to the Jedinica policije za specijalističku podršku (Law čl. 87 st. 4) -/
  supportUnit : Bool
  /-- the day of the work, `YYYYMMDD` -/
  day : Nat
  deriving Repr

def lawSource (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law,
    act := "Zakon o policijskim službenicima Unsko-sanskog kantona",
    gazette := "Službeni glasnik Unsko-sanskog kantona 27/24 – prečišćeni tekst", article := article }

/-- Rulebook čl. 5 st. 1 with čl. 4 (quoted above): 30 % of the basic salary.

Conditions: a post reserved for police officers; the basic salary of the post is the officer's; the Rulebook is in force (adopted on 5. 8. 2014,
čl. 8: the day after). -/
def rulebook : Norm Officer (Qty .basisPoint) :=
  { source := { jurisdiction := .canton "Unsko-sanski", rank := .bylaw,
                act := "Pravilnik o radnim mjestima za koja se dodijeljuje trajni dodatak na plaću za posebne uslove rada i visini dodatka izraženog procentualno",
                gazette := "Službeni glasnik Unsko-sanskog kantona 14/14, 11/24", article := "čl. 5 st. 1" }
    enacted := 20140806
    scope := fun o => o.policePost = true ∧ o.rankOfPost = true ∧ 20140806 ≤ o.day
    deontic := exactly fun _ => pct 30 }

/-- Law čl. 87 st. 3 with st. 1 (quoted above): 35 % of the basic salary.

Conditions: a post for which the minister has decided on the supplement (st. 1), which Rulebook čl. 4 did for every police post; the basic salary
of the post is the officer's; the text of 8/24 is in force. Exception: the support unit (st. 4). -/
def law : Norm Officer (Qty .basisPoint) :=
  { source := lawSource "čl. 87 st. 3"
    enacted := 20240316
    scope := fun o => o.policePost = true ∧ o.rankOfPost = true ∧ 20240316 ≤ o.day
    exceptions := [{ source := lawSource "čl. 87 st. 4", holds := fun o => o.supportUnit = true }]
    deontic := exactly fun _ => pct 35 }

/-- A policajac on an ordinary police post, paid for work in August 2026. With the base of 450 KM and the coefficient 2,70 the basic salary is
1.215 KM: 364,50 KM by the Rulebook, 425,25 KM by the Law. -/
def witness : Officer := { policePost := true, rankOfPost := true, supportUnit := false, day := 20260803 }

/-- The two amounts of the witness, in fening. -/
theorem witness_amounts :
    (45000 * 270 / 100) * 30 / 100 = (km 364 50).val ∧ (45000 * 270 / 100) * 35 / 100 = (km 425 25).val := by decide

/-- The two collide for every officer outside the support unit, from 16. 3. 2024 on, and for no one else. -/
theorem collide_iff (o : Officer) :
    Collide rulebook law o ↔
      o.policePost = true ∧ o.rankOfPost = true ∧ 20240316 ≤ o.day ∧ o.supportUnit = false := by
  constructor
  · intro ⟨_, ⟨⟨h₁, h₂, h₃⟩, hx⟩, _⟩
    refine ⟨h₁, h₂, h₃, ?_⟩
    have hn : ¬ o.supportUnit = true := hx _ (List.mem_singleton.2 rfl)
    simpa using hn
  · intro ⟨h₁, h₂, h₃, h₄⟩
    refine ⟨Norm.applies_of_no_exceptions rfl ⟨h₁, h₂, Nat.le_trans (by decide) h₃⟩, ⟨⟨h₁, h₂, h₃⟩, ?_⟩, ?_⟩
    · intro e he
      have e' := List.mem_singleton.1 he
      subst e'
      show ¬ o.supportUnit = true
      simp [h₄]
    · exact clash_exactly (Qty.ne_of_val_ne (by decide))

theorem unsettled : ¬ Settled rulebook law ∧ ¬ Settled law rulebook :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

theorem witness_collides : Collide rulebook law witness :=
  (collide_iff witness).2 ⟨rfl, rfl, by decide, rfl⟩

/-- A policajac on an ordinary police post in August 2026: the Rulebook orders a supplement of 30 % of the basic salary, the Law one of 35 %. One
supplement on one basic salary cannot be both. The Rulebook stands below the Law, so no reconciling rule decides. -/
theorem conflict : GenuineConflict rulebook law :=
  ⟨witness, witness_collides, unsettled⟩

/-- *Lex superior*: where they collide the Law is the norm to apply, so 35 % is owed. -/
theorem law_prevails : Prevails law rulebook witness :=
  (superior_beats_posterior (a := law) (b := rulebook) rfl (by decide) (fun h => h) (fun h => h)
    witness_collides.2.1 witness_collides.1).2

/-- Control, the reading not taken: the amendment of 8/24 ended the Rulebook's figure by itself on the day it entered into force. -/
def rulebookEnded : Norm Officer (Qty .basisPoint) :=
  { rulebook with exceptions := [{ source := lawSource "čl. 87 st. 3", holds := fun o => 20240316 ≤ o.day }] }

/-- On that reading the Rulebook's 30 % and the Law's 35 % never govern the same day. -/
theorem not_genuine_if_ended : ¬ GenuineConflict rulebookEnded law :=
  fun ⟨_, h⟩ => not_genuine_of_defeated (Or.inl ⟨_, List.mem_singleton.2 rfl, h.1.2.1.1.2.2⟩) h

end BihLaw.Findings.Bih2440
