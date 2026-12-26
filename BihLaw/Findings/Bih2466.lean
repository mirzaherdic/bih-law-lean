import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2466: staff of the Indirect Taxation Authority: damages withheld from the salary by the director's decision (rulebook čl. 91) vs no withholding without consent or a court's final decision (Zakon o radu u institucijama BiH čl. 51)

Formalized in MH-1850.

Pravilnik o disciplinskoj i materijalnoj odgovornosti zaposlenih u Upravi za indirektno oporezivanje (Službeni glasnik BiH 6/20; "P"):
* čl. 91 st. 1: 'Kada šteta i iznos naknade štete nisu sporni, a zaposleni priznaje odgovornost za štetu, direktor donosi rješenje kojim se zaposleni obavezuje da nadoknadi nastalu štetu.'
* st. 2: the business service 'izvršit će naplatu na ime naknade štete obustavom od ostvarene neto mjesečne plate zaposlenog, u iznosu i na način određen u rješenju iz stava (1) ovog člana.'

Zakon o radu u institucijama Bosne i Hercegovine (26/04 to 88/23; "ZR") čl. 51: 'Poslodavac ne može, bez saglasnosti zaposlenika ili konačne odluke nadležnog suda, svoje potraživanje prema njemu
naplatiti uskraćivanjem isplate plate ili nekog njenog dijela, uskraćivanjem isplate naknade plate ili dijela naknade plate zaposlenika.'

**Whom ZR governs.** Employees: Zakon o Upravi za indirektno oporezivanje (89/05; "ZU") čl. 34 st. 4, 'osim ako nije drugačije propisano ovim zakonom ili Zakonom o sistemu indirektnog oporezivanja'
(written as `yields`; neither has a rule on withholding). Civil servants: Zakon o državnoj službi čl. 45 and ZR čl. 1 st. 3, as the civil service law has no rule on withholding either.

**How far the delegations reach.** ZU čl. 64 st. 2 leaves the rulebook the 'postupak za utvrđivanje materijalne odgovornosti', čl. 57 st. 4 'ostala pitanja disciplinske i materijalne odgovornosti';
ZR čl. 70 st. 5 the 'izvršenje odluke' of the commissions for damage. None says that the salary may be withheld without consent, and čl. 91 is a case without a commission. A rulebook made under them stays bound by čl. 51.

**Admission is not consent.** Čl. 91 asks that the employee admits the liability; čl. 51 asks for consent to collecting from the salary. The rulebook itself keeps the two apart: under čl. 101 st. 1 tač. b the
employee signs a 'suglasnost za dobrovoljno namirenje iznosa naknade štete putem administrativne zabrane na platu', may instead pay (tač. a), and otherwise the Authority goes to court (st. 2).
If the admission were itself the consent, nothing would collide (`compatible_with_consent`).

Conduct: whether the business service withholds the sum from the salary.
-/

namespace BihLaw.Findings.Bih2466

inductive Staff where
  /-- 'zaposlenik' (ZU čl. 34 st. 4) -/
  | employee
  /-- 'državni službenik' (ZU čl. 34 st. 3) -/
  | civilServant
  deriving Repr, DecidableEq

/-- A claim of the Authority for damage against a member of its staff. -/
structure Claim where
  staff : Staff
  /-- 'šteta i iznos naknade štete nisu sporni' -/
  undisputed : Bool
  /-- 'zaposleni priznaje odgovornost za štetu' -/
  admitsLiability : Bool
  /-- The director's decision under čl. 91 st. 1 has been made. -/
  directorDecided : Bool
  /-- 'saglasnost zaposlenika' to collecting from the salary -/
  consentsToWithholding : Bool
  /-- 'konačna odluka nadležnog suda' on the claim -/
  courtDecision : Bool
  deriving Repr

/-- P čl. 91 st. 1 and 2 (quoted above).

Conditions: damage and amount undisputed, liability admitted, the director's decision made. Duty: withhold. -/
def withhold : Norm Claim Bool :=
  { source := { jurisdiction := .state, rank := .bylaw,
                act := "Pravilnik o disciplinskoj i materijalnoj odgovornosti zaposlenih u Upravi za indirektno oporezivanje",
                gazette := "Službeni glasnik BiH 6/20", article := "čl. 91 st. 1–2" }
    scope := fun c => c.undisputed = true ∧ c.admitsLiability = true ∧ c.directorDecided = true
    deontic := .duty fun _ withheld => withheld = true }

/-- ZR čl. 51 (quoted above).

Conditions: a claim of the employer against a member of staff (the situation type). Prohibition: no withholding without consent or a court's final decision; both stand in the article's own words, so they
are part of what it asks. Yields to the two laws of ZU čl. 34 st. 4. -/
def noWithholding : Norm Claim Bool :=
  { source := { jurisdiction := .state, rank := .law, act := "Zakon o radu u institucijama Bosne i Hercegovine",
                gazette := "Službeni glasnik BiH 26/04, 7/05, 48/05, 60/10, 32/13, 93/17, 59/22, 88/23", article := "čl. 51" }
    scope := fun _ => True
    yields := fun src => src.act = "Zakon o Upravi za indirektno oporezivanje" ∨
      src.act = "Zakon o sistemu indirektnog oporezivanja u Bosni i Hercegovini"
    deontic := .duty fun c withheld => withheld = true → c.consentsToWithholding = true ∨ c.courtDecision = true }

/-- A member of staff admits having damaged a vehicle and does not dispute the sum, but does not agree to deductions from the salary; there is no court decision. -/
def witness (k : Staff) : Claim :=
  { staff := k, undisputed := true, admitsLiability := true, directorDecided := true, consentsToWithholding := false, courtDecision := false }

theorem collide (k : Staff) : Collide withhold noWithholding (witness k) := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl trivial, ?_⟩
  intro c ⟨hw, hn⟩
  cases hn hw with
  | inl h => cases h
  | inr h => cases h

/-- The witness, an employee: the rulebook orders the business service to withhold the sum, the labour law forbids it. A bylaw against a law that does not yield to it: genuine. `collide` gives the same
for a civil servant. -/
theorem conflict : GenuineConflict withhold noWithholding :=
  ⟨witness .employee, collide .employee,
    unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h.elim (by decide) (by decide))⟩

/-- *Lex superior* names the law as the norm to apply; it does not reconcile the two. -/
theorem law_prevails (c : Claim) (ha : noWithholding.applies c) (hb : withhold.applies c) : Prevails noWithholding withhold c :=
  (superior_beats_posterior (a := noWithholding) (b := withhold) rfl (by decide) (fun h => h.elim (by decide) (by decide))
    (fun h => h) ha hb).2

/-- Control: with consent to the withholding, or if the admission counted as such consent, both are met by withholding. -/
theorem compatible_with_consent (c : Claim) (h : c.consentsToWithholding = true) : ¬ Collide withhold noWithholding c :=
  fun hc => hc.2.2 true ⟨rfl, fun _ => Or.inl h⟩

end BihLaw.Findings.Bih2466
