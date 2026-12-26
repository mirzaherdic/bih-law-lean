import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2458: an employee of the Indirect Taxation Authority sues against a final disciplinary or damages decision: 30 days (rulebook čl. 75, 103) vs one year (Zakon o radu u institucijama BiH čl. 83 st. 4, 5)

Formalized in MH-1850. Same shape as BIH-0045.

Pravilnik o disciplinskoj i materijalnoj odgovornosti zaposlenih u Upravi za indirektno oporezivanje (Službeni glasnik BiH 6/20; "P"), čl. 75 and, in the same words for the commission for
damage, čl. 103: 'Protiv odluke Drugostepene komisije donesene po žalbi …, zaposleni može podnijeti tužbu nadležnom sudu u roku od 30 dana od dana dostavljanja konačne odluke, …'.

Zakon o radu u institucijama Bosne i Hercegovine (26/04 to 88/23; "ZR"):
* čl. 83 st. 4: 'Zaposlenik može podnijeti tužbu pred Sudom Bosne i Hercegovine zbog povrede prava iz radnog odnosa, …';
* st. 5: 'Zastarjelost nastupa u roku od jedne godine od dana dostave odluke kojom je povrijeđeno njegovo pravo, odnosno od dana saznanja za povredu prava iz radnog odnosa.'

**Why ZR governs.** Zakon o Upravi za indirektno oporezivanje (89/05; "ZU") čl. 34 st. 4: 'Na zaposlenike se primjenjuju odredbe Zakona o radu u institucijama BiH, osim ako nije drugačije
propisano ovim zakonom ili Zakonom o sistemu indirektnog oporezivanja'. That clause is written as `yields` to those two laws. Neither has a rule on the lawsuit.

**How far the delegation reaches.** ZU čl. 57 st. 4 lets the rulebook regulate 'disciplinski postupak, rokovi, … kao i ostala pitanja disciplinske i materijalne odgovornosti', čl. 64 st. 2 the
procedure for damage. The clause of čl. 34 st. 4 asks for a rule in the law itself, and the lawsuit follows the procedure the rulebook may regulate; it is no part of it.

Modelling choices.
* Situation: a second-instance decision on the appeal of a 'zaposlenik' (not a civil servant), and a lawsuit against it. The silence of the second instance is left out.
* Days from a common origin; a year is 365 days. The law's year is counted from the service of the **first** decision, the count least favourable to the conflict.
* Conduct: whether the court hears the lawsuit (`true`) or rejects it as late. 'Zastarjelost' and the rulebook's time limit both decide until when it can succeed.
* The absolute limitation of three years (ZR čl. 86) is longer and plays no part.
-/

namespace BihLaw.Findings.Bih2458

/-- A lawsuit of an employee ('zaposlenik') of the Authority against a second-instance decision made on an appeal. -/
structure Suit where
  /-- The employee claims a breach of a right from employment (ZR čl. 83 st. 4). -/
  claimsBreach : Bool
  /-- Day the first-instance decision was served. -/
  firstServed : Nat
  /-- Day the final decision was served ('dana dostavljanja konačne odluke'). -/
  finalServed : Nat
  /-- Day of the lawsuit. -/
  filed : Nat
  deriving Repr

def rulebookSource (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw,
    act := "Pravilnik o disciplinskoj i materijalnoj odgovornosti zaposlenih u Upravi za indirektno oporezivanje",
    gazette := "Službeni glasnik BiH 6/20", article }

/-- P čl. 75 and 103 (quoted above).

Conditions: a decision of the second-instance commission made on an appeal (the situation type). Compliant: the lawsuit is heard only if brought within 30 days of the service of the
final decision. -/
def thirtyDays : Norm Suit Bool :=
  { source := rulebookSource "čl. 75, 103"
    scope := fun _ => True
    deontic := .duty fun s heard => heard = true → s.filed ≤ s.finalServed + 30 }

/-- ZR čl. 83 st. 4 and 5 (quoted above).

Conditions: the employee claims a breached right from employment and sues less than a year after the decision was served. Allowed: the lawsuit is heard. Yields to the two laws ZU čl. 34 st. 4
names ('osim ako nije drugačije propisano ovim zakonom ili Zakonom o sistemu indirektnog oporezivanja'). -/
def oneYear : Norm Suit Bool :=
  { source := { jurisdiction := .state, rank := .law, act := "Zakon o radu u institucijama Bosne i Hercegovine",
                gazette := "Službeni glasnik BiH 26/04, 7/05, 48/05, 60/10, 32/13, 93/17, 59/22, 88/23", article := "čl. 83 st. 4–5" }
    scope := fun s => s.claimsBreach = true ∧ s.firstServed ≤ s.filed ∧ s.filed < s.firstServed + 365
    yields := fun src => src.act = "Zakon o Upravi za indirektno oporezivanje" ∨
      src.act = "Zakon o sistemu indirektnog oporezivanja u Bosni i Hercegovini"
    deontic := .permission fun _ heard => heard = true }

/-- Every lawsuit later than 30 days after the final decision and within a year of the first one. -/
theorem collide_of_day (s : Suit) (hb : s.claimsBreach = true) (h₀ : s.firstServed ≤ s.finalServed)
    (h₁ : s.finalServed + 30 < s.filed) (h₂ : s.filed < s.firstServed + 365) : Collide oneYear thirtyDays s :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨hb, by omega, h₂⟩, Norm.applies_of_no_exceptions rfl trivial,
    true, rfl, fun hd => absurd (hd rfl) (by omega)⟩

/-- Dismissed on day 0; the appeal is refused by a decision served on day 60; the lawsuit is brought on day 240. -/
def witness : Suit := { claimsBreach := true, firstServed := 0, finalServed := 60, filed := 240 }

/-- An employee dismissed in disciplinary proceedings sues six months after the final decision was served, claiming a breach of a right from employment. The labour law allows it (within a
year), the rulebook has it late (30 days). A bylaw against a law; the labour law yields only to two laws, not to the rulebook: genuine. -/
theorem conflict : GenuineConflict oneYear thirtyDays :=
  ⟨witness, collide_of_day witness rfl (by decide) (by decide) (by decide),
    unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h.elim (by decide) (by decide)) (fun h => h)⟩

/-- *Lex superior* names the law as the norm to apply; it does not reconcile the two. -/
theorem law_prevails (s : Suit) (ha : oneYear.applies s) (hb : thirtyDays.applies s) : Prevails oneYear thirtyDays s :=
  (superior_beats_posterior (a := oneYear) (b := thirtyDays) rfl (by decide) (fun h => h.elim (by decide) (by decide))
    (fun h => h) ha hb).2

end BihLaw.Findings.Bih2458
