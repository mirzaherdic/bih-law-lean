import BihLaw.Defeasible

/-!
# BIH-2104: foreign children left out of the co-financing of private kindergartens in Kanton Sarajevo (Programme 2026/27) vs equal conditions for all children (preschool law čl. 3, 7)

Formalized in MH-1530.

Programme (Službene novine Kantona Sarajevo 16/26):
* 'U skladu sa čl. 3. i 7. Zakona o predškolskom odgoju i obrazovanju u Kantonu Sarajevo … sačinjen je Program'
* 'Korisnici ovog Programa su porodice/djeca predškolskog uzrasta, državljani Bosne i Hercegovine, sa adresom stalnog boravka na području
  Kantona Sarajevo.' 'Strani državljani nisu korisnici ovog programa.'
* 'Sufinansiranje u iznosu od 235,00 KM mjesečno, ostvaruju djeca koja koriste usluge cjelodnevnog boravka i 120,00 KM mjesečno, djeca koja
  koriste usluge poludnevnog boravka'.

Zakon o predškolskom odgoju i obrazovanju u Kantonu Sarajevo (26/08, 21/09, 33/21, 31/22):
* čl. 3: 'obrazovne vlasti u Kantonu Sarajevo i ustanove … obavezni su primjenjivati i poštivati principe i norme utvrđene ovim Zakonom i
  osigurati odgoj i obrazovanje pod jednakim uvjetima za svu djecu.'
* čl. 7 st. 1: 'Svako dijete ima jednako pravo pristupa i jednake mogućnosti učešća … bez diskriminacije po bilo kojem osnovu.' St. 2: 'Jednak
  pristup i jednake mogućnosti podrazumijevaju obezbjeđivanje jednakih uvjeta i prilika za sve, za početak i nastavak daljeg odgoja i obrazovanja.'

The state framework law (88/07) čl. 3 and 6 says the same in nearly the same words (`conflict_framework`).

**The reading the result rests on** (`Reading`). 'Jednaki uvjeti' may reach what the canton pays towards the price (`.price`), or only enrolment and
the programme (`.accessOnly`, čl. 18 st. 2 'jednake mogućnosti za prijem sve djece'); then nothing collides (`no_collision_accessOnly`). For the first:
čl. 7 st. 2 speaks of conditions for starting and continuing, without a limit; the Programme is made 'u skladu sa čl. 3. i 7.' and calls the
co-financing the foundation of 'obrazovanje dostupno svima', so its maker takes the price as one of these conditions. No provision of the
law names citizenship as a condition of anything in the canton's kindergartens.

**A justified difference.** The state Zakon o zabrani diskriminacije čl. 5 lets measures rest on citizenship 'na način predviđen zakonom', with a
legitimate aim and in proportion. The Programme is a minister's act and no provision of the preschool law provides for the difference. The norm below
is the duty of equal conditions (čl. 3, čl. 7 st. 2), which has no such reservation.

**Situation.** Two children alike in everything the Programme asks for but citizenship, so also in the permanent address in the canton. Families with
three or more children have other amounts and are left out of both norms.
-/

namespace BihLaw.Findings.Bih2104

/-- Two children of the same position in a private kindergarten in Kanton Sarajevo. Each field but the last two holds for both. -/
structure TwoChildren where
  /-- from six months to the start of school, in the comprehensive development programme -/
  preschoolAge : Bool
  /-- permanent address in Kanton Sarajevo -/
  permanentAddress : Bool
  /-- the institution is registered, keeps to the limits on prices and has a contract with the Ministry -/
  institutionContracted : Bool
  /-- enrolled through EMIS-predškolsko, and the parents pay their part in time -/
  enrolledAndPaying : Bool
  /-- the month lies in the period from 1. 9. 2026 to 30. 8. 2027 -/
  inPeriod : Bool
  /-- fewer than three children in either family -/
  basicAmount : Bool
  fullDay : Bool
  /-- the first child is a citizen of BiH -/
  firstCitizen : Bool
  /-- the second child is a foreign national without the citizenship of BiH -/
  secondForeign : Bool
  deriving Repr

/-- What the Ministry pays for each of them, KM a month. -/
structure Paid where
  first : Nat
  second : Nat
  deriving Repr

/-- The basic amounts of the Programme, KM a month. -/
def amount (s : TwoChildren) : Nat := if s.fullDay then 235 else 120

def programme : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .bylaw,
    act := "Program sufinansiranja boravka djece predškolske dobi u privatnim predškolskim ustanovama na području Kantona Sarajevo u školskoj 2026/27. godini",
    gazette := "Službene novine Kantona Sarajevo 16/26", article := "Program" }

def cantonLaw : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law, act := "Zakon o predškolskom odgoju i obrazovanju u Kantonu Sarajevo",
    gazette := "Službene novine Kantona Sarajevo 26/08, 21/09, 33/21, 31/22", article := "čl. 3, čl. 7 st. 1 i 2" }

def frameworkLaw : Source :=
  { jurisdiction := .state, rank := .law, act := "Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 88/07", article := "čl. 3, čl. 6 st. 1 i 2" }

/-- What equal conditions reach. -/
inductive Reading where
  /-- also the canton's contribution to the price of the place -/
  | price
  /-- enrolment and the programme only -/
  | accessOnly
  deriving Repr, DecidableEq

/-- The Programme ('Ciljna grupa' with 'Iznos i uvjeti', quoted above). Conditions: those of the Programme for both children, the first a citizen, the
second a foreign national. Compliant: the amount for the first, nothing for the second. -/
def coFinancing : Norm TwoChildren Paid :=
  { source := programme
    scope := fun s => s.preschoolAge = true ∧ s.permanentAddress = true ∧ s.institutionContracted = true ∧ s.enrolledAndPaying = true ∧
      s.inPeriod = true ∧ s.basicAmount = true ∧ s.firstCitizen = true ∧ s.secondForeign = true
    deontic := .duty fun s c => c.first = amount s ∧ c.second = 0 }

/-- Čl. 3 and čl. 7 st. 1 and 2 (or framework čl. 3 and 6). Conditions: children of preschool age; none of citizenship. Compliant, on `.price`: the
education authority pays the same for two children who otherwise stand alike. On `.accessOnly` the duty says nothing about payments. -/
def equalConditions (src : Source) (r : Reading) : Norm TwoChildren Paid :=
  { source := src
    scope := fun s => s.preschoolAge = true
    deontic := .duty fun _ c => r = .price → c.first = c.second }

/-- Two children in the same private kindergarten, full day; the families live permanently in Sarajevo; the second child is a foreign national. -/
def witness : TwoChildren := ⟨true, true, true, true, true, true, true, true, true⟩

theorem collide (src : Source) : Collide coFinancing (equalConditions src .price) witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl rfl, ?_⟩
  intro c h
  have h1 : c.first = 235 := h.1.1
  have h2 : c.second = 0 := h.1.2
  have h3 : c.first = c.second := h.2 rfl
  omega

/-- The witness in words: the Ministry owes KM 235 for the first child and, by the same Programme, nothing for the second, who differs from the first
only in citizenship. The law has it secure education under equal conditions for all children. Bylaw against law, neither yields. -/
theorem conflict : GenuineConflict coFinancing (equalConditions cantonLaw .price) :=
  ⟨witness, collide _, unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- The same against the state framework law, which binds the cantons' education authorities (čl. 3). -/
theorem conflict_framework : GenuineConflict coFinancing (equalConditions frameworkLaw .price) :=
  ⟨witness, collide _, unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- The canton's law is the norm to apply (*lex superior*). -/
theorem law_prevails : Prevails (equalConditions cantonLaw .price) coFinancing witness :=
  (superior_beats_posterior (a := equalConditions cantonLaw .price) (b := coFinancing) rfl (by decide) (fun h => h) (fun h => h)
    (collide cantonLaw).2.1 (collide cantonLaw).1).2

/-- The other reading: equal conditions of enrolment and programme only. Nothing collides. -/
theorem no_collision_accessOnly (src : Source) (s : TwoChildren) : ¬ Collide coFinancing (equalConditions src .accessOnly) s :=
  fun h => h.2.2 ⟨amount s, 0⟩ ⟨⟨rfl, rfl⟩, fun h => Reading.noConfusion h⟩

/-- Control: the clash comes from paying one child and not the other. A canton that paid for nobody would treat both alike. -/
theorem equal_if_nobody_paid (src : Source) (s : TwoChildren) :
    ∃ f, (equalConditions src .price).deontic = .duty f ∧ f s ⟨0, 0⟩ :=
  ⟨_, rfl, fun _ => rfl⟩

end BihLaw.Findings.Bih2104
