import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0574: where a health worker of higher or secondary education does the internship: in health institutions, and only a part with a private practitioner of at least five years (Županija Posavska, Zakon o zdravstvenoj zaštiti čl. 81 st. 3 and 5) vs the whole internship or a part with such a practitioner (Pravilnik 3/25 čl. 6)

Županija Posavska: Zakon o zdravstvenoj zaštiti (Narodne novine Županije Posavske 6/03, 1/13, 13/19, 7/26; 6/03 with the
three amending laws applied in `corpus/`, not an official consolidation). čl. 81 is original 2003 text; none of the
amending laws changes it (the edit list in `scripts/corpus/amendments/` has no entry for it). The minister's Pravilnik o
pripravničkom stažu i stručnom ispitu zdravstvenih djelatnika više i srednje stručne spreme (Narodne novine Županije
Posavske 3/25; adopted 'Na temelju članka 80., članka 126. točke 1., 2.,3.' of the law; in force on adoption, 19.3.2025,
čl. 29; no amending act to 14/26). Both govern together since 19.3.2025. Formalized in MH-628.

Law čl. 81 st. 3: 'Pripravnički staž obavlja se u zdravstvenim ustanovama.' St. 5: 'Dio pripravničkog staža zdravstveni
djelatnici mogu obavljati kod zdravstvenog djelatnika visoke stručne spreme koji obavlja privatnu praksu, najmanje pet
godina.' čl. 80 indent 2: the ministry prescribes 'uvjete što ih moraju ispunjavati zdravstvene ustanove i privatni
zdravstveni djelatnici kod kojih zdravstveni djelatnici provode pripravnički staž'. čl. 2 st. 2 keeps the two apart:
'u okviru zdravstvenih ustanova i privatnih praksi'.
Rulebook čl. 1: it governs the internship of 'zdravstvenih djelatnika više i srednje stručne spreme'; čl. 2 st. 2: it
lasts six months; čl. 5: 'Pripravnički staž obavlja se u zdravstvenim ustanovama koje ispunjavaju sljedeće uvjete: …';
čl. 6: 'Pripravnički staž ili njegov dio, pripravnici mogu obavljati kod zdravstvenog djelatnika visoke stručne spreme
koji obavlja privatnu praksu (u daljnjem tekstu:nositelj privatne prakse ) najmanje pet godina , a koji ispunjava uvjete
iz članka 5. ovog Pravilnika.'

Modelling choices.
* Situation: an internship (pripravnički staž) of a health worker of higher or secondary education (rulebook čl. 1; the
  law's čl. 81 covers every health worker's internship), done after the rulebook entered into force; the private
  practitioner who offers to host it: a health worker of higher education, in private practice for at least five years
  (law čl. 81 st. 5, rulebook čl. 6, the same words), who meets the conditions of rulebook čl. 5. Conduct: how much of
  the internship is done with the private practitioner: none, a part, or the whole.
* Law čl. 81 st. 3 and 5 are read together as one duty: the internship is done in health institutions, and a part (not
  the whole) may be done with a qualified private practitioner ('Dio' in st. 5 against the rulebook's 'ili njegov
  dio'). St. 5 is the only provision of the law that lets any of it be done outside the institutions. A private
  practice is not a health institution in the law (čl. 2 st. 2, čl. 80 indent 2 name them side by side).
* The law calls the internship 'vježbenički staž' in čl. 76 and 'pripravnički staž' in čl. 77, 80, 81; čl. 77 st. 2
  speaks of the 'obveznog pripravničkog staža' of health workers of higher and secondary education, the internship the
  rulebook governs. Read as one internship.
* Rulebook čl. 6 is a permission: 'mogu obavljati'. Its witness is the whole internship with the practitioner.
* Cantonal bylaw against cantonal law, neither yields: `unsettled_of_rank_ne`.
-/

namespace BihLaw.Findings.Bih0574

/-- An internship and the private practitioner who would host it. -/
structure Internship where
  /-- The intern is a health worker of higher or secondary (not university) education (rulebook čl. 1). -/
  higherOrSecondary : Bool
  /-- The host is a health worker of higher education in private practice for at least five years (law čl. 81 st. 5,
  rulebook čl. 6). -/
  qualifiedPractitioner : Bool
  /-- The host meets the conditions of rulebook čl. 5 (units, a full-time health worker with the exam, equipment). -/
  meetsRulebookArt5 : Bool
  deriving Repr

/-- How much of the internship is done with the private practitioner. -/
inductive Share where
  | none
  | part
  | whole
  deriving DecidableEq, Repr

def lawSrc (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law, act := "Zakon o zdravstvenoj zaštiti",
    gazette := "Narodne novine Županije Posavske 6/03, 1/13, 13/19, 7/26", article }

def rulebookSrc (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .bylaw,
    act := "Pravilnik o pripravničkom stažu i stručnom ispitu zdravstvenih djelatnika više i srednje stručne spreme",
    gazette := "Narodne novine Županije Posavske 3/25", article }

/-- Law čl. 81 st. 3: "Pripravnički staž obavlja se u zdravstvenim ustanovama.", with st. 5: "Dio pripravničkog staža
zdravstveni djelatnici mogu obavljati kod zdravstvenog djelatnika visoke stručne spreme koji obavlja privatnu praksu,
najmanje pet godina."

Conditions encoded: every internship of a health worker (none; the law's rule is general). Compliant: nothing is done
with the private practitioner, or a part is and the practitioner is of higher education with at least five years of
private practice. The whole internship outside the health institutions is never compliant. -/
def lawCompliant (i : Internship) (c : Share) : Prop :=
  c = .none ∨ (c = .part ∧ i.qualifiedPractitioner = true)

/-- Law čl. 81 st. 3 and 5 as one duty (`lawCompliant`), over every internship. -/
def lawPlace : Norm Internship Share :=
  { source := lawSrc "čl. 81 st. 3 and 5"
    scope := fun _ => True
    deontic := .duty lawCompliant }

/-- Rulebook čl. 6: "Pripravnički staž ili njegov dio, pripravnici mogu obavljati kod zdravstvenog djelatnika visoke
stručne spreme koji obavlja privatnu praksu (u daljnjem tekstu:nositelj privatne prakse ) najmanje pet godina , a koji
ispunjava uvjete iz članka 5. ovog Pravilnika."

Conditions encoded: an intern of higher or secondary education (čl. 1); a practitioner of higher education with at
least five years of private practice who meets the conditions of čl. 5. No exception is written elsewhere (čl. 27-28
concern the examination board and the repealed rulebook). Allowed: the whole internship or a part with the
practitioner. -/
def rulebookPlace : Norm Internship Share :=
  { source := rulebookSrc "čl. 6"
    scope := fun i => i.higherOrSecondary = true ∧ i.qualifiedPractitioner = true ∧ i.meetsRulebookArt5 = true
    deontic := .permission fun _ c => c = .whole ∨ c = .part }

/-- Witness: a nurse who finished secondary nursing school in 2026 does the whole six-month internship with a doctor
who has run a private practice in the Županija for seven years and meets the conditions of rulebook čl. 5. -/
def witness : Internship := { higherOrSecondary := true, qualifiedPractitioner := true, meetsRulebookArt5 := true }

theorem collide : Collide rulebookPlace lawPlace witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl trivial,
    ⟨.whole, .inl rfl, by
      intro h
      rcases h with h | ⟨h, _⟩ <;> exact Share.noConfusion h⟩⟩

/-- The witness in words: a nurse of secondary education does the whole six-month internship with a doctor in private
practice for seven years who meets the conditions of rulebook čl. 5. Rulebook čl. 6 allows it ('Pripravnički staž ili
njegov dio'); law čl. 81 st. 3 requires the internship in health institutions and st. 5 lets only a part ('Dio') be done
with such a practitioner. The rulebook allows what the law forbids. It is a bylaw of the law of the same canton and
neither yields, so no reconciling rule decides (*lex superior* names the law). -/
theorem conflict : GenuineConflict rulebookPlace lawPlace :=
  ⟨witness, collide, unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Control: a part of the internship with the qualified practitioner honours both: the rulebook allows nothing beyond
the law there. -/
theorem part_lawful (i : Internship) (h : rulebookPlace.applies i) : lawCompliant i .part :=
  .inr ⟨rfl, h.1.2.1⟩

/-- Control: for an intern of university education the rulebook does not govern; nothing collides. -/
theorem no_collision_university (i : Internship) (h : i.higherOrSecondary = false) :
    ¬ Collide rulebookPlace lawPlace i := by
  intro ⟨⟨⟨hs, _⟩, _⟩, _, _⟩
  rw [h] at hs
  exact Bool.noConfusion hs

end BihLaw.Findings.Bih0574
