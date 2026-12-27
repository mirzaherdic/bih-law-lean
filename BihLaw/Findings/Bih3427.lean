import BihLaw.Findings.Bih3306

/-!
# BIH-3427: Candidate for the police, police officer up for promotion or candidate for or member of the police board in Unsko-sanski kanton charged with an offence punishable by up to five years: not eligible, or dismissed from the board, once criminal proceedings run (Zakon o policijskim službenicima čl. 46 tač. f, čl. 75 st. 2 tač. c, čl. 125 st. 4 tač. g, čl. 125b st. 4 tač. a) vs consequences of proceedings begin only with the convicting judgment (FBiH Zakon o krivičnom postupku čl. 19)

Formalized in MH-2434. Cantonal act: Zakon o policijskim službenicima Unsko-sanskog kantona (Službeni glasnik Unsko-sanskog kantona 27/24 – prečišćeni tekst). Federal act: Zakon o krivičnom
postupku Federacije Bosne i Hercegovine ("ZKP", Službene novine Federacije BiH 35/03 to
74/20), an unofficial consolidation in `corpus/`.

* čl. 46 tač. f: 'Da bi bila zaposlena kao policijski službenik, osoba mora ispunjavati sljedeće opće uvjete: … da protiv nje nije pokrenut krivični postupak;' Čl. 45 st. 1: the police body
  excludes candidates who do not meet the conditions.
* čl. 75 st. 1: 'Policijski službenik dobija naredni viši čin kada se ispune svi sljedeći uvjeti: … c) da policijski službenik ima preporuku komisije za unapređenje'; st. 2: 'Pri davanju
  preporuke … komisija za unapređenje vodi računa da policijski službenik ispunjava sve sljedeće kriterije: … c) da se protiv njega ne vodi krivični postupak ili disciplinski postupak za
  tešku povredu službene dužnosti ili da se ne nalazi pod suspenzijom;'
* čl. 125 st. 4 tač. g: 'Član policijskog odbora može biti svaka osoba koja: … da se protiv njega ne vodi krivični postupak;' The Government appoints (st. 2).
* čl. 125b st. 4 tač. a: 'Vlada Kantona će na prijedlog ministra razriješiti policijski odbor ili člana policijskog odbora ako: a) prestane ispunjavati neki od uvjeta iz člana 125. ovog
  Zakona;' Read as an order ('će'); the minister's proposal is a step of the procedure.
* čl. 114 st. 1: 'Policijski službenik će biti suspendiran iz policijskog organa ako je protiv njega pokrenut krivični postupak, odnosno ako je protiv njega potvrđena optužnica'.

**Shared parts.** The person, the decision, the norm of ZKP čl. 19 (quoted there), its exception, **the decision that a bar on a post is a 'ograničenje određenih prava'** and the controls on
the other readings are in `BihLaw/Findings/Bih3299.lean`; the entry condition, its controls and the witness in `Bih3306.lean` and `Bih3302.lean`. This module also holds what BIH-3430, 3437,
3441, 3445, 3447, 3449, 3455 and 3459 share.

**'Vodi računa da … ispunjava sve sljedeće kriterije' is binding**, decided once for USK, HNK, SBK, TK and ŽZH. The object of the care is that the officer meets **all** criteria. Without the
recommendation there is no promotion (st. 1). For what the commission only weighs the acts say something else: 'uzima u obzir i disciplinske mjere' (čl. 75 st. 5, here and in the others).
They call the criteria conditions: 'ispuni uvjete' of čl. 75 st. 2 tač. b and c (čl. 74 st. 3), 'ispunjava uvjete iz člana 75.' (čl. 78 st. 1). ZDK, BPK and Kanton 10 write 'utvrđuje da …
ispunjava sve' in the same place. As a mere factor the rule collides with nothing (`no_conflict_if_mere_factor`).

**'Ili' between the criteria of one point asks for all of them**, decided once for USK, ZDK and BPK: the point is one of criteria that must all be met; as alternatives a suspended officer
would pass for want of criminal proceedings, and a prosecuted one for not being suspended. Kanton 10 lists the same criteria as separate points (čl. 86 st. 2 tač. c, f, g). As true
alternatives the point would bar only an officer who meets none of them (`StartedIfNoneMet`); where the act orders the suspension once the indictment is confirmed (USK, BPK), the conflict
stays even so (`conflict_if_alternatives_and_suspension_is_ordered`), unless the suspension is itself held back by čl. 19 (BIH-2146, BIH-2147).

**No day named.** 'Pokrenut' and 'vodi se' name no stage. Čl. 19 can be read as giving the first day of such a bar, and then nothing collides (`no_collision_if_zkp_sets_the_day`; this kept
BIH-3311 a candidate). Not taken: the body checks a fact on the day it decides, whether proceedings run, and nothing in the act defers it. The words do not exclude the other reading.

**A right still to be acquired.** An officer has a post but not yet the rank: `holds` is false. On the reading that čl. 19 covers only rights already held nothing collides
(`Bih3306.no_conflict_on_narrow_reading`),
except for a member of the board in office, who is dismissed (`conflict_board_dismissal`).

**Suspension because of the same proceedings** (čl. 114 st. 1) is no other ground: it is a consequence of the proceedings too. Real other grounds (the other criteria, a better applicant)
honour both laws (`Bih3299.no_collision_with_other_ground`); the witness has none.
-/

namespace BihLaw.Findings.Bih3427

open BihLaw Bih3299 Bih3302 Bih3306

/-! ## Shared with the other findings of MH-2434 -/

/-! `Bih3306.Started` is used for promotion and for the board too. Conditions: the person does not yet have the post or the rank; criminal proceedings are started and have not ended ('pokrenut', 'vodi se'), for any offence. -/

/-- A criterion that joins 'da se ne vodi krivični postupak' with others by 'ili', read as true alternatives. `met`: one of the others is met. The bar then needs that none is. -/
def StartedIfNoneMet (met : Person → Prop) (s : Person) : Prop := Started s ∧ ¬ met s

/-- 'Ili' as true alternatives: an officer who is prosecuted but meets one of the other alternatives is not barred, and nothing collides. -/
theorem no_collision_if_other_alternative_met (src : Source) (met : Person → Prop) (r : Reading) (s : Person) (h : met s) :
    ¬ Collide (bar src (StartedIfNoneMet met)) (notBefore r) s :=
  fun hc => hc.1.1.2 h

/-- 'Ili' as true alternatives, the other one being that the officer is not suspended, in an act that orders the suspension once the indictment is confirmed (`h`): the conflict stays. -/
theorem conflict_if_alternatives_and_suspension_is_ordered {src : Source} {c : String} (hs : src.jurisdiction = .canton c) (notSuspended : Person → Prop)
    (h : ∀ s : Person, s.indictmentConfirmed = true → ¬ notSuspended s) : GenuineConflict (bar src (StartedIfNoneMet notSuspended)) (notBefore .anyRight) :=
  ⟨negligent, collision ⟨⟨rfl, rfl⟩, h _ rfl⟩ trivial rfl rfl rfl rfl rfl, unsettled hs _ _⟩

/-- The criteria as mere factors ('vodi računa' without 'sve'): the commission has to weigh the proceedings, not to refuse. Written as a duty every decision honours. -/
def factor (src : Source) : Norm Person Decision := { source := src, scope := Started, deontic := .duty fun _ _ => True }

/-- On that reading nothing collides. -/
theorem no_conflict_if_mere_factor (src : Source) (r : Reading) : ¬ GenuineConflict (factor src) (notBefore r) :=
  fun ⟨_, ⟨_, _, hc⟩, _⟩ => hc .grant ⟨trivial, fun e => Decision.noConfusion e⟩

/-- The reading not taken of a bar that names no day: čl. 19 gives its first day. Then nothing collides, whatever the provision. -/
theorem no_collision_if_zkp_sets_the_day (src : Source) (case : Person → Prop) (r : Reading) (s : Person) :
    ¬ Collide (bar src fun s => case s ∧ begun s = true) (notBefore r) s :=
  fun ⟨ha, hb, _⟩ => Bool.false_ne_true (hb.1.2.symm.trans ha.1.2)

/-! ## BIH-3427 -/

def usk (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law, act := "Zakon o policijskim službenicima Unsko-sanskog kantona",
    gazette := "Službeni glasnik Unsko-sanskog kantona 27/24 – prečišćeni tekst", article }

/-- The witness in words: the indictment of a person who applies for the police is confirmed for a grave bodily injury by negligence, punishable by up to three years. There is no detention, no ban by the
court, no judgment, and every other condition is met. Čl. 46 tač. f shuts the applicant out; under ZKP čl. 19 such a consequence begins only on the day of the convicting judgment. -/
theorem conflict : GenuineConflict (bar (usk "čl. 46 tač. f") Started) (notBefore .anyRight) := conflict_of rfl

/-- Promotion: the same indictment of a police officer who applies for a higher rank and meets every other criterion. Tač. c keeps the commission from recommending the officer, and without the
recommendation there is no promotion; under ZKP čl. 19 such a consequence begins only on the day of the convicting judgment. -/
theorem conflict_promotion : GenuineConflict (bar (usk "čl. 75 st. 2 tač. c") Started) (notBefore .anyRight) := conflict_of rfl

/-- The police board: the same indictment of a citizen who applies in the public competition. Tač. g keeps the Government from appointing the person. -/
theorem conflict_board : GenuineConflict (bar (usk "čl. 125 st. 4 tač. g") Started) (notBefore .anyRight) := conflict_of rfl

/-- A member of the board in office. Conditions: the person holds the post; the condition of čl. 125 st. 4 tač. g is no longer met, because criminal proceedings run. -/
def StartedInOffice (s : Person) : Prop := s.holds = true ∧ s.started = true

/-- Čl. 125b st. 4 tač. a: the same indictment of a member in office. The Government has to dismiss the member. A right already held is taken away, so the conflict stays on both readings of what
čl. 19 covers (`r`: every right, or only rights already held). -/
theorem conflict_board_dismissal (r : Reading) (hr : r = .anyRight ∨ r = .heldRight) :
    GenuineConflict (bar (usk "čl. 125b st. 4 tač. a") StartedInOffice) (notBefore r) :=
  ⟨{ negligent with holds := true }, collision ⟨rfl, rfl⟩ (by rcases hr with h | h <;> subst h <;> trivial) rfl rfl rfl rfl rfl, unsettled rfl _ _⟩

/-- 'Ili da se ne nalazi pod suspenzijom' as a true alternative: čl. 114 st. 1 orders the suspension once the indictment is confirmed (`h`), so the officer of the witness meets neither. -/
theorem conflict_promotion_if_alternatives (notSuspended : Person → Prop) (h : ∀ s : Person, s.indictmentConfirmed = true → ¬ notSuspended s) :
    GenuineConflict (bar (usk "čl. 75 st. 2 tač. c") (StartedIfNoneMet notSuspended)) (notBefore .anyRight) :=
  conflict_if_alternatives_and_suspension_is_ordered rfl notSuspended h

end BihLaw.Findings.Bih3427
