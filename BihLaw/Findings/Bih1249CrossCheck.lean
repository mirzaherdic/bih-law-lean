import BihLaw.Defeasible

/-!
# BIH-1249, cross-check (MH-1261)

Second, independent formalization, written from the claim and the articles in `corpus/` before the first module was
opened (`docs/method/cross-check.md`). Acts: Zakon o obrazovanju odraslih (Narodne novine Hercegbosanske županije 1/17),
čl. 1–24, 32–37, 39–43; Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH
18/03), čl. 1–5, 15–21, 29–33, 59–61; Zakon o osnovnom školstvu (Narodne novine Hercegbosanske županije 12/04, 12/08),
čl. 1–6.

**Claim.** In Kanton 10 a sixteen-year-old without finished primary school may be made to pay for the primary education
programme for adults; the state framework law gives every child, anyone under 18, primary education free of charge.

## Readings

* *Čl. 16 st. 5 of the state law has two sentences.* 'Obavezno obrazovanje je besplatno' reaches compulsory education,
  which may be over at sixteen. 'Besplatno osnovno obrazovanje osigurava se svoj djeci' names primary education and all
  children, without the compulsory years; st. 6 sets the age at eighteen. The second sentence is the one formalized.
* *Primary education taken as an adult* is still primary education: the cantonal programme is one of 'osnovno
  obrazovanje' (čl. 6 st. 3 tač. a, čl. 10 st. 2 tač. a) and ends with the certificate of the ninth grade (čl. 22 st. 3).
  The state law binds institutions registered for adult education too (čl. 1), leaves adult education to the cantons only
  'u skladu s principima i standardima definiranim ovim zakonom' (čl. 20), and forbids reducing them (čl. 1).
* *Čl. 33 st. 1* names several payers with 'ili'. It is a permission to leave the cost with any of them, so with the
  participant; an organizer that finds another payer breaks neither law.
* *Public money.* A cost financed by public funds may not be charged to the participant (čl. 39 st. 1 tač. c; čl. 34 and 35
  finance running costs of organizers founded by the canton or a municipality). It is an exception to the permission.
-/

namespace BihLaw.Findings.Bih1249CrossCheck

def zoo (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o obrazovanju odraslih",
    gazette := "Narodne novine Hercegbosanske županije 1/17", article }

def okvirni (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 18/03", article }

/-- What the programme gives. -/
inductive Program where
  /-- 'Programi osnovnog obrazovanja odraslih' (čl. 10 st. 2 tač. a). -/
  | osnovnoObrazovanje
  /-- Any other programme of čl. 10 st. 2 and 3. -/
  | drugi
  deriving DecidableEq, Repr

/-- A cost of one person's attendance of a programme. -/
structure Trosak where
  /-- The organizer carries out adult education in Kanton 10 and is registered for it (cantonal čl. 1, 9, 18; an
  institution registered for adult education in the sense of state čl. 1). -/
  registriraniOrganizatorK10 : Bool
  program : Program
  /-- The person's age in full months, a started month counted as full. -/
  dobMjeseci : Nat
  zavrsioOsnovno : Bool
  /-- 'Status učenika' in regular schooling. -/
  statusUcenika : Bool
  /-- This cost is financed by public funds (cantonal čl. 34, 35, 39 st. 1 tač. c). -/
  javnaSredstva : Bool

/-- Who bears the cost. -/
inductive Platilac where
  | polaznik
  | poslodavac
  | zavodZaZaposljavanje
  | drugiSubjekt
  deriving DecidableEq, Repr

/-- Cantonal čl. 19 st. 2: "Polaznik obrazovanja odraslih u smislu ovog Zakona može biti osoba starija od 15 godina koja
nije završila osnovno obrazovanje, odnosno osoba koja je starija od 18 godina, a da pri tom nema status učenika." (Čl. 2
st. 2 tač. a defines adults in the same way.) -/
def Trosak.polaznik (s : Trosak) : Prop :=
  ((180 < s.dobMjeseci ∧ s.zavrsioOsnovno = false) ∨ 216 < s.dobMjeseci) ∧ s.statusUcenika = false

/-- Cantonal čl. 33 st. 1: "Troškove pohađanja obrazovanja odraslih snose polaznici, poslodavac kod kojega je uposlen ili
Zavod za zapošljavanje kroz posebne projekte kao i drugi zainteresirani subjekti sukladno mogućnostima." No programme is
left out. Exception, čl. 39 st. 1 tač. c: an organizer is fined if it 'od polaznika naplati troškove koji se financiraju
javnim sredstvima'. -/
def trosakPolaznika : Norm Trosak Platilac :=
  { source := zoo "čl. 33 st. 1", enacted := 20170208,
    scope := fun s => s.registriraniOrganizatorK10 = true ∧ s.polaznik,
    exceptions := [{ source := zoo "čl. 39 st. 1 tač. c", holds := fun s => s.javnaSredstva = true }],
    deontic := .permission fun _ _ => True }

/-- State čl. 16 st. 5: "Obavezno obrazovanje je besplatno. Besplatno osnovno obrazovanje osigurava se svoj djeci." St. 6:
"Dijete u smislu ovog zakona je svaka osoba do navršene osamnaeste godine života." Bound: the cantonal authorities and the
institutions registered for adult education (čl. 1). Complying: the child does not bear the cost. -/
def besplatnoDjeci : Norm Trosak Platilac :=
  { source := okvirni "čl. 16 st. 5", enacted := 20030701,
    scope := fun s => s.registriraniOrganizatorK10 = true ∧ s.program = .osnovnoObrazovanje ∧
      s.zavrsioOsnovno = false ∧ s.dobMjeseci ≤ 216,
    deontic := .duty fun _ p => p ≠ .polaznik }

/-- A person of sixteen without finished primary school, not a pupil, enrolled in the primary education programme for
adults of a registered organizer in Kanton 10. The cost is not covered by public funds. -/
def witness : Trosak :=
  { registriraniOrganizatorK10 := true, program := .osnovnoObrazovanje, dobMjeseci := 192, zavrsioOsnovno := false,
    statusUcenika := false, javnaSredstva := false }

theorem unsettled : ¬ Settled trosakPolaznika besplatnoDjeci ∧ ¬ Settled besplatnoDjeci trosakPolaznika :=
  unsettled_of_order_ne (by simp [trosakPolaznika, besplatnoDjeci, zoo, okvirni]) (fun h => h) (fun h => h)

/-- In `witness` the person is a participant of adult education under the cantonal law, which lets the cost be left with
them, and a child in primary education under the state law, which must be free for them. -/
theorem conflict : GenuineConflict trosakPolaznika besplatnoDjeci := by
  refine ⟨witness, ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, .polaznik, trivial, fun h => h rfl⟩, unsettled⟩
  · simp [trosakPolaznika, witness, Trosak.polaznik]
  · simp [trosakPolaznika, witness]
  · simp [besplatnoDjeci, witness]
  · simp [besplatnoDjeci]

/-- Control: where public funds finance the cost, the cantonal law does not let the participant be charged and nothing
collides. -/
theorem javna_sredstva_bez_sukoba (s : Trosak) (h : s.javnaSredstva = true) :
    ¬ Collide trosakPolaznika besplatnoDjeci s :=
  not_collide_of_defeated_left ⟨_, List.Mem.head _, h⟩

/-- Control: every collision concerns a participant older than fifteen and not yet eighteen, in a primary programme. -/
theorem samo_petnaest_do_osamnaest (s : Trosak) (h : Collide trosakPolaznika besplatnoDjeci s) :
    180 < s.dobMjeseci ∧ s.dobMjeseci ≤ 216 ∧ s.program = .osnovnoObrazovanje := by
  obtain ⟨⟨⟨_, ha, _⟩, _⟩, ⟨⟨_, hp, _, hd⟩, _⟩, _⟩ := h
  refine ⟨?_, hd, hp⟩
  rcases ha with ⟨h, _⟩ | h <;> omega

/-! ## Added after the comparison with the first module

The first module shows that nothing collides if the canton's own Zakon o osnovnom školstvu čl. 5 st. 3 keeps the programme free
for children. The blind module had read that article without weighing it. Even if it reaches the adult programme, it does not
take children out of čl. 33 st. 1: the adult education law is the later act of the same order and rank, and neither rule is
narrower than the other. -/

/-- Cantonal Zakon o osnovnom školstvu (12/04, 12/08) čl. 5 st. 3: "Obvezno osnovno obrazovanje i odgoj je besplatno za svu djecu
…", st. 4: a child is anyone under 18. Read at its widest, as reaching every primary programme. In force on publication
(čl. 100); 12/08 changed only st. 1 of the article. -/
def skolskiZakon : Norm Trosak Platilac :=
  { source := { jurisdiction := .canton "10", rank := .law, act := "Zakon o osnovnom školstvu",
                gazette := "Narodne novine Hercegbosanske županije 12/04, 12/08", article := "čl. 5 st. 3" },
    enacted := 20041231,
    scope := fun s => s.program = .osnovnoObrazovanje ∧ s.zavrsioOsnovno = false ∧ s.dobMjeseci ≤ 216,
    deontic := .duty fun _ p => p ≠ .polaznik }

/-- Within the canton the later law on adult education prevails, so its permission to charge the child stands. -/
theorem kasniji_zakon_prevladava : Settled trosakPolaznika skolskiZakon := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by simp [trosakPolaznika, skolskiZakon, zoo], by decide, by decide⟩, ?_⟩
  intro β hp
  cases β with
  | specialis =>
    -- A child of eight in the regular school falls under the school law only.
    have h := hp.2.2.1 { witness with dobMjeseci := 96, statusUcenika := true } ⟨rfl, rfl, by decide⟩
    simp [trosakPolaznika, Trosak.polaznik] at h
  | posterior => exact absurd hp.2.2.2.2 (by decide)
  | superior =>
    rcases hp.1 with ⟨_, h⟩ | ⟨h, _⟩ | h
    · exact absurd h (by decide)
    · cases h
    · exact h
  | express =>
    rcases hp with h | h
    · exact h
    · exact h.1

end BihLaw.Findings.Bih1249CrossCheck
