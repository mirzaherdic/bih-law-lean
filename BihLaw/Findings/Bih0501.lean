import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0501: interest on a late general VAT refund: from the day after 30 days from filing the return (Zakon o PDV čl. 52 st. 7) vs from the day after the refund deadline (Pravilnik o primjeni Zakona o PDV čl. 92 st. 5)

Zakon o porezu na dodatu vrijednost (Službeni glasnik BiH 9/05, 35/05, 100/08, 33/17, 46/23, 80/23, 20/25; the
Parliamentary Assembly's unofficial consolidated text of April 2025 in `corpus/`). Pravilnik o primjeni Zakona o porezu
na dodatu vrijednost (Službeni glasnik BiH 93/05 with thirteen amending rulebooks to 45/26 applied in `corpus/`).
Formalized in MH-591.

Delegation. Law čl. 52 st. 9: 'Propise kojima se obuhvataju detaljni uslovi i način povrata ulaznog poreza donosi UIO.';
čl. 70 st. 2: 'UIO donosi propise za provođenje ovog zakona …'. Neither lets the UIO move the day interest starts that
st. 7 fixes; neither is a clause st. 7 yields to (`yields` unset).

Dates. Law čl. 52 is the text of 9/05 (the amending laws 35/05, 100/08, 33/17, 46/23, 80/23 and 20/25 were read in
MH-591 in the Authority's copies: none touches čl. 39 or 52; the 9/05 copy has st. 7 with 'u roku iz stava 3. i 4.').
Rulebook čl. 92 st. 5 is the text of 93/05 (its st. 3 then), renumbered by 35/08 čl. 19, which inserted st. 3 and 4.
Both govern in 2026, the year of the witness.

The norms.
* Law čl. 52 st. 1: a taxpayer whose input tax exceeds its output tax for the period 'ima pravo na povrat razlike'.
  St. 4: 'Svaki dospjeli povrat iz stava 1. ovog člana, na zahtjev obveznika, vrši se najkasnije u roku od 60 dana po
  isteku roka za predaju prijave za PDV.' St. 6: exporters within 30 days of filing. St. 7: 'Obveznik, koji ne primi
  razliku u PDV-u u roku iz st. 3. i 4. ovog člana, ima pravo na kamatu po stopi propisanoj zakonom kojim se regulira
  stopa zatezne kamate, počevši od prvog dana nakon isteka roka od 30 dana od dana podnošenja prijave za PDV.' The
  return is filed 'do 10-og u mjesecu po isteku poreskog perioda' (čl. 39 st. 2).
* Rulebook čl. 92 st. 5: 'Ako Uprava ne izvrši povrat razlike ulaznog poreza u propisanim rokovima, obveznik PDV-a ima
  pravo na propisanu kamatu koja počinje teći prvog dana po isteku rokova za povrat do dana prenosa sredstava na račun
  PDV obveznika.' A refund is requested in the return (rulebook čl. 90 st. 2, field 80).

Reading of st. 7's cross-reference. 'u roku iz st. 3. i 4.' names two paragraphs with their own deadlines: st. 3 for an
unused tax credit (six months), st. 4 for a requested refund (60 days after the filing deadline). A taxpayer is under one
of them, so st. 7 is read as 'in the deadline of st. 3 or st. 4, whichever applies'; requiring both would leave st. 7
with no case. For a requested refund its condition is that the refund was not received within st. 4's deadline. The
start of interest st. 7 fixes (the day after 30 days from filing) is earlier than that deadline: an odd rule, perhaps
written for the exporters of st. 6, but its words are plain. The exporters' case is not claimed: both scopes are
restricted to taxpayers who are not exporters under st. 6.

Modelling choices.
* Days are counted as calendar days from a fixed epoch (in the witness: the day of 2026, 1 January = 1). A period 'od
  dana' or 'po isteku' does not count its first day: 30 days from filing on day `f` end on day `f + 30`, so interest
  under st. 7 starts on day `f + 31`; 60 days after the filing deadline `d` end on day `d + 60`, so the refund is late if
  received after day `d + 60`, and interest under the rulebook starts on day `d + 61`. That counting is the formalizer's,
  done once and stated.
* Conduct: the first day for which the UIO pays interest. Law st. 7 is read as a duty on the UIO (the taxpayer's right):
  interest for every day from day `f + 31`, so the first day paid is no later than that. The rulebook is read as allowing
  interest that starts on day `d + 61` (a permission: what it says is due is lawful). The kind is `permission_conflict`.
* Bylaw against law, neither yields: `unsettled_of_rank_ne`.

Recheck (MH-2216): rejected. The Zakon o postupku indirektnog oporezivanja (Službeni glasnik BiH 89/05, 100/13; čl. 2
and 14 are the text of 89/05), later than čl. 52 (9/05), regulates the interest on a late refund itself:
* čl. 14 st. 3: 'Kada UIO ne izvrši povrat u datom roku, obavezan je po službenoj dužnosti platiti zateznu kamatu prema
  članu 10. ovog zakona.' St. 4: 'Zatezna kamata teče od dana isteka roka za povrat do dana izdavanja naloga za povrat.'
* čl. 2 st. 2: 'U slučaju da su odredbe drugih zakona u suprotnosti s odredbama ovog zakona, primjenjuju se odredbe ovog
  zakona.'
Čl. 14 st. 1 and 2 leave to the law on each tax the refund ('povrat svakog iznosa') and its deadline ('u roku utvrđenom
zakonom za svaki indirektni porez'), not the interest: čl. 13 st. 1 lists the two apart (tač. a and d), and st. 3 and 4 send
to čl. 10 of the same law, not to the tax laws. So st. 7's own start of interest is contrary to st. 4 and is not applied;
the clause is written as an `Exception` of st. 7 (`lawInterestInForce`), and nothing collides (`not_genuine`). The rulebook's
start is that of st. 4 (`rulebook_follows_procedure_law`). `conflict` stays as the reading not taken: čl. 52 st. 7 applied
as a special rule for VAT in spite of the clause.
-/

namespace BihLaw.Findings.Bih0501

open BihLaw

/-- A VAT return claiming a refund, and when the refund was paid. Days counted from a fixed epoch. -/
structure Refund where
  /-- Input tax exceeds output tax for the period, so a refund is due (law čl. 52 st. 1). -/
  refundDue : Bool
  /-- The taxpayer requested the refund in the return (law čl. 52 st. 4 'na zahtjev obveznika'; rulebook čl. 90 st. 2). -/
  requested : Bool
  /-- The taxpayer is an exporter with the 30-day refund of law čl. 52 st. 6 (not claimed). -/
  exporter : Bool
  /-- The day the return was filed. -/
  filedDay : Nat
  /-- The last day for filing the return (law čl. 39 st. 2: the 10th of the month after the period). -/
  filingDeadline : Nat
  /-- The day the refund reached the taxpayer's account. -/
  paidDay : Nat
  deriving Repr

/-- What the UIO does. -/
structure Interest where
  /-- The first day for which interest is paid. -/
  fromDay : Nat
  deriving DecidableEq, Repr

def lawSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o porezu na dodatu vrijednost",
    gazette := "Službeni glasnik BiH 9/05, 35/05, 100/08, 33/17, 46/23, 80/23, 20/25", article }

def rulebookSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Pravilnik o primjeni Zakona o porezu na dodatu vrijednost",
    gazette := "Službeni glasnik BiH 93/05, 21/06, 60/06, 6/07, 100/07, 35/08, 65/10, 85/17, 44/20, 47/22, 87/22, 62/23, 25/25, 45/26",
    article }

/-- The refund was not received within law čl. 52 st. 4: "najkasnije u roku od 60 dana po isteku roka za predaju
prijave za PDV". -/
def lateUnderSt4 (r : Refund) : Prop := r.filingDeadline + 60 < r.paidDay

/-- Law čl. 52 st. 7: "Obveznik, koji ne primi razliku u PDV-u u roku iz st. 3. i 4. ovog člana, ima pravo na kamatu …,
počevši od prvog dana nakon isteka roka od 30 dana od dana podnošenja prijave za PDV.", with st. 1 and 4.

Conditions encoded: a refund due and requested, not received within st. 4's deadline (not an exporter under st. 6).
Compliant: interest paid from day `filedDay + 31` or earlier. -/
def lawInterest : Norm Refund Interest :=
  { source := lawSrc "čl. 52 st. 7"
    scope := fun r => r.refundDue = true ∧ r.requested = true ∧ r.exporter = false ∧ lateUnderSt4 r
    deontic := .duty fun r i => i.fromDay ≤ r.filedDay + 31 }

/-- Rulebook čl. 92 st. 5: "Ako Uprava ne izvrši povrat razlike ulaznog poreza u propisanim rokovima, obveznik PDV-a ima
pravo na propisanu kamatu koja počinje teći prvog dana po isteku rokova za povrat …".

Conditions encoded: a refund due and requested, not paid within the deadline that governs it, law čl. 52 st. 4 (not an
exporter). Allowed: interest from the day after that deadline, day `filingDeadline + 61`. -/
def rulebookInterest : Norm Refund Interest :=
  { source := rulebookSrc "čl. 92 st. 5"
    scope := fun r => r.refundDue = true ∧ r.requested = true ∧ r.exporter = false ∧ lateUnderSt4 r
    deontic := .permission fun r i => i.fromDay = r.filingDeadline + 61 }

/-- Witness (days of 2026): return for February filed on 10 March (day 69), its last day; refund paid 20 May
(day 140). -/
def witness : Refund :=
  { refundDue := true, requested := true, exporter := false, filedDay := 69, filingDeadline := 69, paidDay := 140 }

theorem collide_of (r : Refund) (hd : r.refundDue = true) (hq : r.requested = true) (he : r.exporter = false)
    (hl : lateUnderSt4 r) (hf : r.filedDay < r.filingDeadline + 30) : Collide rulebookInterest lawInterest r :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨hd, hq, he, hl⟩, Norm.applies_of_no_exceptions rfl ⟨hd, hq, he, hl⟩,
    ⟨⟨r.filingDeadline + 61⟩, rfl, fun h => by simp only at h; omega⟩⟩

theorem collide : Collide rulebookInterest lawInterest witness :=
  collide_of witness rfl rfl rfl (by simp [lateUnderSt4, witness]) (by decide)

/-- The witness in words: a trader that is not an exporter files its VAT return for February 2026 on 10 March, the
last day (law čl. 39 st. 2), with input tax above output tax, and asks for the refund. St. 4's deadline ends on 9 May;
the UIO pays on 20 May, so the refund is late. Under law čl. 52 st. 7 interest runs from 10 April, the first day after
30 days from filing; under rulebook čl. 92 st. 5 it runs from 10 May, the first day after the refund deadline. Interest
starting on 10 May, which the rulebook allows, leaves unpaid the interest for 10 April to 9 May the law grants. This holds
only if čl. 52 st. 7 still governs, which MH-2216 denies (`not_genuine` below): the reading not taken. It is a
bylaw of the law and neither yields, so no reconciling rule decides (*lex superior* names the law). -/
theorem conflict : GenuineConflict rulebookInterest lawInterest :=
  ⟨witness, collide, unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Control: a return filed 30 or more days after its deadline: the rulebook's start is no later than the law's, so
interest from it meets the law; nothing collides. -/
theorem no_collision_late_return (r : Refund) (h : r.filingDeadline + 30 ≤ r.filedDay) :
    ¬ Collide rulebookInterest lawInterest r := by
  intro ⟨_, _, ⟨i, hi, hn⟩⟩
  simp only at hi hn
  omega

/-- Control: a refund paid within st. 4's deadline earns no interest under either text; nothing collides. -/
theorem no_collision_in_time (r : Refund) (h : r.paidDay ≤ r.filingDeadline + 60) :
    ¬ Collide rulebookInterest lawInterest r := by
  intro ⟨⟨⟨_, _, _, hl⟩, _⟩, _, _⟩
  simp only [lateUnderSt4] at hl
  omega

/-! ## The law on indirect tax procedure (MH-2216) -/

def procedureSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o postupku indirektnog oporezivanja",
    gazette := "Službeni glasnik BiH 89/05, 100/13", article }

/-- The first day of interest under the procedure law čl. 14 st. 4: "Zatezna kamata teče od dana isteka roka za povrat …".
The deadline is the tax law's (čl. 14 st. 2), here day `filingDeadline + 60`; its last day is still in time, so the first
day of delay is the next one. -/
def procedureStart (r : Refund) : Nat := r.filingDeadline + 61

/-- Procedure law čl. 14 st. 3 and 4: "Kada UIO ne izvrši povrat u datom roku, obavezan je po službenoj dužnosti platiti
zateznu kamatu …"; the interest "teče od dana isteka roka za povrat …".

Conditions encoded: a refund due and requested, not made within its deadline (not an exporter, as in the other norms).
Compliant: interest paid from day `procedureStart` or earlier. -/
def procedureInterest : Norm Refund Interest :=
  { source := procedureSrc "čl. 14 st. 3 and 4"
    scope := fun r => r.refundDue = true ∧ r.requested = true ∧ r.exporter = false ∧ lateUnderSt4 r
    deontic := .duty fun r i => i.fromDay ≤ procedureStart r }

/-- Procedure law čl. 2 st. 2: "U slučaju da su odredbe drugih zakona u suprotnosti s odredbama ovog zakona, primjenjuju se
odredbe ovog zakona." It takes out of čl. 52 st. 7 every case in which its start of interest is not that of čl. 14 st. 4. -/
def procedureLawClause : Exception Refund :=
  { source := procedureSrc "čl. 2 st. 2 with čl. 14 st. 4"
    holds := fun r => r.filedDay + 31 ≠ procedureStart r }

/-- Law čl. 52 st. 7 as it applies beside the procedure law. -/
def lawInterestInForce : Norm Refund Interest :=
  { lawInterest with exceptions := [procedureLawClause] }

/-- No genuine conflict: wherever the rulebook's start would leave interest under čl. 52 st. 7 unpaid, the two laws name
different days, so the procedure law's čl. 2 st. 2 has čl. 14 st. 4 applied instead of čl. 52 st. 7. -/
theorem not_genuine : ¬ GenuineConflict rulebookInterest lawInterestInForce := by
  intro ⟨r, ⟨_, ⟨_, hex⟩, ⟨i, hi, hn⟩⟩, _⟩
  apply hex procedureLawClause (List.mem_singleton.mpr rfl)
  show r.filedDay + 31 ≠ r.filingDeadline + 61
  have hi' : i.fromDay = r.filingDeadline + 61 := hi
  have hn' : ¬ i.fromDay ≤ r.filedDay + 31 := hn
  omega

/-- In the witness of `conflict` the clause removes čl. 52 st. 7. -/
theorem displaced_in_witness : lawInterestInForce.Defeated witness :=
  ⟨procedureLawClause, List.mem_singleton.mpr rfl, show (69 : Nat) + 31 ≠ 69 + 61 by decide⟩

/-- The rulebook's start of interest meets the procedure law in every case. -/
theorem rulebook_follows_procedure_law (r : Refund) : ¬ Collide rulebookInterest procedureInterest r := by
  intro ⟨_, _, ⟨i, hi, hn⟩⟩
  have hi' : i.fromDay = r.filingDeadline + 61 := hi
  exact hn (Nat.le_of_eq hi')

end BihLaw.Findings.Bih0501
