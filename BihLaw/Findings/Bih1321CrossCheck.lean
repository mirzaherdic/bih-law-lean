import BihLaw.Defeasible

/-!
# BIH-1321, cross-check (MH-1314)

Second formalization, written without reading `BihLaw.Findings.Bih1321` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1314 and the texts in `corpus/canton-10/zakon-o-radu/` and
`corpus/fbih/zakon-o-radu/`.

**Both laws**, čl. 114 st. 1: the worker who thinks a right was violated may, within 30 days, ask the employer to honour it.

**Kanton 10**

* čl. 114 st. 2: "Ako poslodavac u roku 30 dana od dana podnošenja zahtjeva za zaštitu prava ili postizanja dogovora o mirnom rješavanju
  spora … ne udovolji tom zahtjevu, radnik može podnijeti tužbu pred mjerodavnim sudom."
* čl. 116 st. 2: after a failed or overlong conciliation "radnik ima pravo podnijeti tužbu mjerodavnom sudu."

**Federation**

* čl. 114 st. 2: the same, but "radnik može u daljem roku od 90 dana podnijeti tužbu pred nadležnim sudom."
* čl. 116 st. 2: the same, but "u rokovima iz člana 114. ovog zakona koji teku od dana okončanja postupka mirenja."
* čl. 114 st. 3: a worker who made no request may not sue, "osim u slučaju zahtjeva radnika za naknadu štete ili drugo novčano
  potraživanje": such claims do not depend on the request, nor so on the period that runs from it. An exception here.

**Reading.** A cantonal permission without a period is read as a permission not limited in time by that law. The words left out are left
out in both places, čl. 114 st. 2 and čl. 116 st. 2, while čl. 12 st. 2 of the same law, on discrimination, keeps "u daljnjem roku od 30
dana": where the cantonal law wants a period, it writes one. Suits for discrimination have that period in both laws and are an exception
to both norms. The federal period is a limit, not advice: "može u daljem roku od 90 dana", and čl. 116 st. 2 calls it a 'rok' for the suit.
A worker can obey both by suing early; the conflict is that the cantonal law allows the later suit the federal law bars. One could also
read the cantonal silence as a gap the federal period fills; then there is no conflict. The two omissions and čl. 12 st. 2 speak against it.

**Čl. 1 of both laws** ends with the same words, "ako drugim zakonom ili međunarodnim ugovorom nije drukčije (drugačije)
određeno". A third law with its own rule for the case (civil servants, police) is an exception to both norms (`thirdLaw`). The clause
does not make one labour law give way to the other: read so widely it would do it in both directions, and then too neither is settled
(`conflict_if_clause_reaches_the_other_law`). Čl. 181 of the federal law ("Nadležni organi kantona donijet će odnosno uskladiti
propise sa ovim zakonom") says that cantonal rules are to follow it, so a cantonal departure is not the 'other law' it leaves room for.

**Same situation.** The federal law applies in the whole Federation, Kanton 10 included; the cantonal law to work in the canton. They
are of different legal orders, so *lex specialis* and *lex posterior* do not order them.
-/

namespace BihLaw.Findings.Bih1321CrossCheck

open BihLaw

/-- A worker's dispute with an employer in which the request has not been granted. -/
structure Situation where
  /-- employed in Kanton 10 under a contract of employment -/
  workerInKanton10 : Bool
  /-- days from the decision, or from learning of the violation, to the request (čl. 114 st. 1); `none`: no request -/
  requestAfter : Option Nat
  /-- the employer did not grant the request within 30 days of it, or of the agreement on peaceful settlement (čl. 114 st. 2) -/
  notGrantedIn30 : Bool
  /-- a conciliation was agreed and has ended without success, or was not ended within the reasonable time (čl. 116 st. 2) -/
  conciliationFailed : Bool
  /-- a claim for damages or another claim for money (federal čl. 114 st. 3) -/
  moneyClaim : Bool
  /-- a claim for protection from discrimination (čl. 12 of both laws) -/
  discrimination : Bool
  otherLawOtherwise : Bool
  deriving Repr, DecidableEq

/-- The suit: brought on a given day, counted from the end of the 30 days of čl. 114 st. 2 or, after a conciliation, from its end;
or not brought. -/
inductive Suit where
  | onDay (day : Nat)
  | none
  deriving Repr, DecidableEq

/-- The Kanton 10 law, in the gazette version read. -/
def k10 (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o radu"
    gazette := "Narodne novine Hercegbosanske županije 10/22", article }

/-- The federal law, in the version read. -/
def fbih (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o radu"
    gazette := "Službene novine Federacije BiH 26/16, 89/18, 23/20 (odluka Ustavnog suda FBiH), 44/22, 39/24", article }

/-- Čl. 1 of either law: "ako drugim zakonom ili međunarodnim ugovorom nije drukčije određeno" (a third law or a treaty). -/
def thirdLaw (source : Source) : Exception Situation :=
  { source, holds := fun s => s.otherLawOtherwise = true }

/-- Čl. 12 st. 2 of either law: discrimination has its own request and its own period for the suit. -/
def discriminationOut (source : Source) : Exception Situation :=
  { source, holds := fun s => s.discrimination = true }

/-- The conditions the two laws share: a request made within 30 days (čl. 114 st. 1), and not granted in 30 days or a conciliation that
failed (čl. 114 st. 2, čl. 116 st. 2). -/
def Refused (s : Situation) : Prop :=
  (∃ d, s.requestAfter = some d ∧ d ≤ 30) ∧ (s.notGrantedIn30 = true ∨ s.conciliationFailed = true)

/-- Kanton 10 čl. 114 st. 2 and čl. 116 st. 2: "radnik može podnijeti tužbu", on whatever day. -/
def cantonal : Norm Situation Suit :=
  { source := k10 "čl. 114 st. 2, čl. 116 st. 2"
    scope := fun s => s.workerInKanton10 = true ∧ Refused s
    exceptions := [discriminationOut (k10 "čl. 12 st. 2"), thirdLaw (k10 "čl. 1")]
    deontic := .permission fun _ c => ∃ d, c = .onDay d }

/-- Federation čl. 114 st. 2 and čl. 116 st. 2: a suit is brought "u daljem roku od 90 dana". -/
def federal : Norm Situation Suit :=
  { source := fbih "čl. 114 st. 2, čl. 116 st. 2"
    scope := Refused
    exceptions := [{ source := fbih "čl. 114 st. 3", holds := fun s => s.moneyClaim = true },
      discriminationOut (fbih "čl. 12 st. 2"), thirdLaw (fbih "čl. 1")]
    deontic := .duty fun _ c => ∀ d, c = .onDay d → d ≤ 90 }

/-- A worker in Kanton 10 who, ten days after a decision on a right that is not a claim for money, asked for that right in vain. -/
def witness : Situation :=
  { workerInKanton10 := true, requestAfter := some 10, notGrantedIn30 := true, conciliationFailed := false
    moneyClaim := false, discrimination := false, otherLawOtherwise := false }

theorem collide : Collide cantonal federal witness := by
  refine ⟨⟨⟨rfl, ⟨10, rfl, by decide⟩, Or.inl rfl⟩, ?_⟩, ⟨⟨⟨10, rfl, by decide⟩, Or.inl rfl⟩, ?_⟩,
    .onDay 91, ⟨91, rfl⟩, ?_⟩
  · simp [cantonal, discriminationOut, thirdLaw, witness]
  · simp [federal, discriminationOut, thirdLaw, witness]
  · intro h
    exact absurd (h 91 rfl) (by decide)

/-- The worker of the witness sues on the 91st day after the employer's 30 days ran out. The cantonal law allows the suit, the federal law
no longer does. -/
theorem conflict : GenuineConflict cantonal federal :=
  ⟨witness, collide, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- A labour law that would give way to any other law, the other labour law included. -/
def Wide (n : Norm Situation Suit) : Norm Situation Suit :=
  { n with yields := fun src => src.rank = .law ∧ src.jurisdiction ≠ n.source.jurisdiction }

/-- If "drugim zakonom" in čl. 1 reached the other labour law, each would give way to the other, and neither would be settled. -/
theorem conflict_if_clause_reaches_the_other_law : GenuineConflict (Wide cantonal) (Wide federal) :=
  ⟨witness, collide,
    fun h => h.2 .express (Or.inl ⟨rfl, by decide⟩),
    fun h => h.2 .express (Or.inl ⟨rfl, by decide⟩)⟩

end BihLaw.Findings.Bih1321CrossCheck
