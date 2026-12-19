import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0504: a person registered voluntarily under rulebook čl. 88a to sell a building, in a month between the purchase of the land and the sale: a return for that calendar month is due (Zakon o porezu na dodatu vrijednost čl. 38 st. 1, čl. 39 st. 1–3) vs chapter XI of the law does not apply and the tax period runs from the purchase to 30 days after the tax point (Pravilnik o primjeni Zakona o PDV čl. 88a st. 2)

Zakon o porezu na dodatu vrijednost (Službeni glasnik BiH 9/05, 35/05, 100/08, 33/17, 46/23, 80/23, 20/25; the
Parliamentary Assembly's unofficial consolidated text of April 2025 in `corpus/`) and the Indirect Taxation Authority's
Pravilnik o primjeni Zakona o porezu na dodatu vrijednost (Službeni glasnik BiH 93/05 and thirteen amending rulebooks
to 45/26, applied in `corpus/`), adopted by the Governing Board under čl. 70 of the law (preamble). Formalized in MH-610.

Dates. Law čl. 38, 39 and 61 are the text of 9/05: the amending laws change čl. 29, 32 and 72–83 (35/05), čl. 29 and 32
(100/08), čl. 26 (33/17), čl. 5 (46/23), čl. 57 (80/23), čl. 54a and 67 (20/25), as read in MH-591 in the Authority's
copies. Rulebook čl. 88a was inserted by 35/08 čl. 18 (`scripts/corpus/amendments/`, edit `insert_article`), and no
later amending rulebook edits it. Both texts govern from 2008 on; the witness is in 2026.

The texts, read whole.
* Law chapter XI ('PERIOD OPOREZIVANJA, OBRAČUNAVANJA I PLAĆANJA PDV-A') is čl. 38 and 39. Čl. 38 st. 1: 'Poreski
  period za koji se obračunava PDV je jedan kalendarski mjesec.' Čl. 39 st. 1: 'Obveznici su dužni svoju PDV obavezu
  obračunatu za određeni poreski period navesti u mjesečnoj PDV prijavi.' St. 2: by the 10th of the month after the
  period. St. 3: 'Obveznik podnosi prijavu za PDV bez obzira da li je obavezan platiti PDV u periodu za koji je prijava
  podnesena.' Čl. 67 st. 1 tač. 4 fines a failure to file 'u skladu sa st. 1. do 4. člana 39.' (300 KM, 'osim u
  slučajevima kada je prijava negativna').
* Law čl. 61 st. 4: 'UIO može uslovno dati rješenje za dobrovoljnu registraciju licu koje kupuje i izgrađuje objekte i
  vrši unapređenja zemljišta u svrhu prodaje obvezniku.' St. 7: 'UIO može bliže propisati postupak dobrovoljne
  registracije prema ovom članu.' Čl. 70 st. 2: 'UIO donosi propise za provođenje ovog zakona …'. Nothing in the law
  lets a bylaw set another tax period or lift the duty to file.
* Rulebook čl. 88a st. 1: persons selling real property to a registered taxpayer may apply for voluntary registration,
  for each plot, building or divisible unit, at the latest 30 days before the tax point. St. 2: 'Na osnovu člana 61.
  stav (4) i (7) Zakona, odredbe iz Glave XI Zakona se ne primjenjuju. Umjesto toga, porezni period se određuje kao
  period od dana kada se građevinsko zemljište ili objekat kupi ili od dana kad započne sa gradnjom do 30 dana po
  nastanku porezne obaveze.' St. 3: cancellation on request before the tax point.

Readings the proof rests on.
* **What čl. 61 st. 4 and 7 allow (`Reading`).** Read as written (`Reading.literal`), 'uslovno dati rješenje' lets the
  Authority attach conditions to a registration and st. 7 lets it set the registration procedure; neither reaches the
  tax period or the duty to file of chapter XI, which bind every registered taxpayer ('Obveznici', 'Obveznik'). Read
  broadly (`Reading.conditionSetsPeriod`), the condition of st. 4 may be a special tax period, so chapter XI is lifted for
  these registrants by the law's own leave, and nothing collides (`no_collision_on_conditionSetsPeriod`). The module
  proves the conflict on `Reading.literal`.
* A person registered under čl. 88a is a registered taxpayer ('obveznik') of the law from the registration on (čl. 61,
  čl. 57 st. 3), so čl. 38 and 39 reach him unless something lifts them.
* Čl. 88a st. 2 lifts the duty to file a return for each calendar month inside its special period: 'se ne primjenjuju'
  disapplies čl. 39 st. 1–3, and the one period ends 30 days after the tax point. It does not forbid filing: the
  rulebook allows not filing (a permission), so the kind stays `permission_conflict`.

Modelling choices.
* Situation: one calendar month after registration, before the month in which the special period ends; whether the
  person is a registered taxpayer that month; whether the registration was made under čl. 88a; whether the month lies
  wholly inside the čl. 88a period, before the month in which it ends. Conduct: whether a VAT return for that calendar
  month is filed by the 10th of the next month.
* Bylaw against law, neither yields: `unsettled_of_rank_ne`.
-/

namespace BihLaw.Findings.Bih0504

/-- How law čl. 61 st. 4 and 7 are read. -/
inductive Reading where
  /-- As written: conditions on the registration and its procedure, not another tax period. -/
  | literal
  /-- The condition of st. 4 may be a special tax period that replaces chapter XI. -/
  | conditionSetsPeriod
  deriving Repr, DecidableEq

/-- One calendar month of a person registered for VAT. -/
structure Month where
  /-- The person is a registered VAT taxpayer in that month (law čl. 38, 39, 57, 61). -/
  registered : Bool
  /-- The registration is a voluntary one under rulebook čl. 88a (law čl. 61 st. 4). -/
  under88a : Bool
  /-- The month lies inside the čl. 88a period, before the month in which that period ends. -/
  insideSpecialPeriod : Bool
  deriving Repr

/-- What the person does for that month. -/
structure Filing where
  /-- A VAT return for that calendar month is filed by the 10th of the next month. -/
  filesMonthlyReturn : Bool
  deriving DecidableEq, Repr

def lawSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o porezu na dodatu vrijednost",
    gazette := "Službeni glasnik BiH 9/05, 35/05, 100/08, 33/17, 46/23, 80/23, 20/25", article }

def rulebookSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Pravilnik o primjeni Zakona o porezu na dodatu vrijednost",
    gazette := "Službeni glasnik BiH 93/05, 21/06, 60/06, 6/07, 100/07, 35/08, 65/10, 85/17, 44/20, 47/22, 87/22, 62/23, 25/25, 45/26",
    article }

/-- On `Reading.conditionSetsPeriod`, a čl. 88a registrant's month inside the special period is out of chapter XI. -/
def specialPeriodByLaw (r : Reading) : Exception Month :=
  { source := lawSrc "čl. 61 st. 4 and 7 (read as allowing a special tax period as a condition)",
    holds := fun s => r = .conditionSetsPeriod ∧ s.under88a = true ∧ s.insideSpecialPeriod = true }

/-- Law čl. 38 st. 1 with čl. 39 st. 1–3: "Poreski period za koji se obračunava PDV je jedan kalendarski mjesec."
"Obveznici su dužni svoju PDV obavezu obračunatu za određeni poreski period navesti u mjesečnoj PDV prijavi." "Prijavu
iz stava 1. ovog člana obveznik podnosi do 10-og u mjesecu po isteku poreskog perioda." "Obveznik podnosi prijavu za
PDV bez obzira da li je obavezan platiti PDV u periodu za koji je prijava podnesena."

Conditions encoded: a registered taxpayer, a calendar month. Compliant: a return for the month is filed by the 10th of
the next month, whether or not VAT is due. Exception: on `Reading.conditionSetsPeriod`, a čl. 88a registrant's month
inside the special period. -/
def monthlyReturn (r : Reading) : Norm Month Filing :=
  { source := lawSrc "čl. 38 st. 1, čl. 39 st. 1–3"
    scope := fun s => s.registered = true
    exceptions := [specialPeriodByLaw r]
    deontic := .duty fun _ f => f.filesMonthlyReturn = true }

/-- Rulebook čl. 88a st. 2: "Na osnovu člana 61. stav (4) i (7) Zakona, odredbe iz Glave XI Zakona se ne primjenjuju.
Umjesto toga, porezni period se određuje kao period od dana kada se građevinsko zemljište ili objekat kupi ili od dana
kad započne sa gradnjom do 30 dana po nastanku porezne obaveze."

Conditions encoded: registered voluntarily under čl. 88a, and the month inside the special period before the month in
which it ends. Allowed: no return for that calendar month. -/
def specialPeriod : Norm Month Filing :=
  { source := rulebookSrc "čl. 88a st. 2"
    scope := fun s => s.registered = true ∧ s.under88a = true ∧ s.insideSpecialPeriod = true
    deontic := .permission fun _ f => f.filesMonthlyReturn = false }

/-- Witness: March 2026 for a person registered under čl. 88a in January, building until the sale in June. -/
def witness : Month :=
  { registered := true, under88a := true, insideSpecialPeriod := true }

theorem monthlyReturn_applies_literal {s : Month} (h : (monthlyReturn .literal).scope s) :
    (monthlyReturn .literal).applies s := by
  refine ⟨h, ?_⟩
  intro e he
  simp only [monthlyReturn, List.mem_singleton] at he
  subst he
  intro ⟨hr, _⟩
  exact Reading.noConfusion hr

theorem collide : Collide (monthlyReturn .literal) specialPeriod witness :=
  ⟨monthlyReturn_applies_literal rfl, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
    ⟨⟨false⟩, rfl, fun h => Bool.noConfusion h⟩⟩

/-- The witness in words: a builder in Banja Luka buys a plot of building land on 15 January 2026 to build a house for
sale to a company registered for VAT, applies under rulebook čl. 88a and is registered for VAT from January. He builds
through the spring and sells the house in June 2026 (the tax point). Take March 2026: no supply, no VAT due. Law
čl. 38 st. 1 and čl. 39 st. 1–3: the tax period is the calendar month, and a registered taxpayer files a return for
March by 10 April, whether or not VAT is due. Rulebook čl. 88a st. 2: chapter XI does not apply; the tax period runs
from 15 January to 30 days after the June tax point, so no return for March is due. The rulebook allows the builder not
to file what the law requires. The rulebook is a bylaw of the law and neither yields, so no reconciling rule decides
(*lex superior* names the law). -/
theorem conflict : GenuineConflict (monthlyReturn .literal) specialPeriod :=
  ⟨witness, collide, unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- On `Reading.conditionSetsPeriod` nothing collides: the law itself lifts chapter XI for the čl. 88a period. -/
theorem no_collision_on_conditionSetsPeriod (s : Month) :
    ¬ Collide (monthlyReturn .conditionSetsPeriod) specialPeriod s := by
  intro ⟨⟨_, hall⟩, ⟨⟨_, h88, hin⟩, _⟩, _⟩
  exact hall (specialPeriodByLaw .conditionSetsPeriod) (List.mem_singleton.mpr rfl) ⟨rfl, h88, hin⟩

/-- Control: a taxpayer registered otherwise (not under čl. 88a) files monthly under both. -/
theorem no_collision_if_not_88a (r : Reading) (s : Month) (h : s.under88a = false) :
    ¬ Collide (monthlyReturn r) specialPeriod s := by
  intro ⟨_, ⟨⟨_, h88, _⟩, _⟩, _⟩
  rw [h] at h88
  exact Bool.noConfusion h88

/-- Control: a month outside the special period (after it ended) is under chapter XI on both. -/
theorem no_collision_outside_period (r : Reading) (s : Month) (h : s.insideSpecialPeriod = false) :
    ¬ Collide (monthlyReturn r) specialPeriod s := by
  intro ⟨_, ⟨⟨_, _, hin⟩, _⟩, _⟩
  rw [h] at hin
  exact Bool.noConfusion hin

end BihLaw.Findings.Bih0504
