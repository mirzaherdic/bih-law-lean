import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0054, cross-check (MH-284)

Second formalization, written without reading `BihLaw.Findings.Bih0054` or the finding's
explanation (docs/method.md, "Cross-check"). Written from the claim and the text in
`corpus/fbih/zakon-o-radu/`.

**The law.** Zakon o radu (Službene novine Federacije BiH 26/16, 89/18, 23/20 (odluka Ustavnog suda
FBiH), 44/22, 39/24; not an official consolidated text, amendments applied in `corpus/`):

* čl. 60 st. 1: "Poslodavac ne može odbiti da zaposli ženu zbog njene trudnoće niti može za vrijeme
  trudnoće, korištenja porođajnog odsustva, te za vrijeme korištenja prava iz čl. 63., 64. i 65.ovog
  zakona otkazati ugovor o radu ženi, odnosno radniku koji se koristi nekim od spomenutih prava."
* čl. 60 st. 2: "Prestanak ugovora o radu na određeno vrijeme ne smatra se otkazom ugovora o radu u
  smislu stava 1. ovog člana."
* čl. 97 st. 1: "Poslodavac može otkazati ugovor o radu radniku, bez obaveze poštivanja otkaznog roka,
  u slučaju da je radnik odgovoran za teži prijestup ili za težu povredu radnih obaveza iz ugovora o
  radu, a koji su takve prirode da ne bi bilo osnovano očekivati od poslodavca da nastavi radni odnos."
* čl. 97 st. 4: the kinds of offences and breaches are set by the collective agreement or the
  pravilnik o radu.
* čl. 100: such a dismissal "u roku od 60 dana od dana saznanja za činjenicu zbog koje se daje otkaz,
  ali najduže u roku od jedne godine od dana učinjene povrede".
* čl. 101: before a dismissal for conduct the employer must let the worker answer the charges.
* čl. 1: the law governs "ako drugim zakonom ili međunarodnim ugovorom nije drugačije određeno".

**The collision.** A pregnant worker employed for an indefinite term is responsible for a breach of
duty that the employer's collective agreement or pravilnik lists as serious. The employer learnt of
it ten days ago, has heard her defence, and (the open term) the breach is of such a nature that the
employer cannot reasonably be expected to continue the employment. Čl. 97 st. 1 allows dismissal
without notice; čl. 60 st. 1 forbids any dismissal "za vrijeme trudnoće". Both are provisions of one
act with no clause on priority, and neither's conditions contain the other's (a pregnant worker
need not have breached anything; a worker in breach need not be pregnant), so neither *lex
specialis* nor *lex posterior* settles it (`conflict`).

**Readings.**

* Čl. 60 st. 1 is read by its words: a prohibition of dismissal "za vrijeme" (during) pregnancy,
  maternity leave and the rights of čl. 63–65, not only of a dismissal *because of* pregnancy, although
  the article's heading is "Zabrana nejednakog postupanja". Under the causal reading (only a dismissal
  motivated by pregnancy is barred) a dismissal for a proven serious breach would fall outside it and
  there would be no conflict. The text gives the temporal reading: the first clause ("zbog njene
  trudnoće") is causal, the second ("za vrijeme") temporal.
* Čl. 60 has no exception for misconduct. Its only carve-out is st. 2 (expiry of a fixed-term
  contract is not a dismissal); the witness has an indefinite-term contract, so st. 2 is not in play
  and is not modelled.
* "takve prirode da ne bi bilo osnovano očekivati od poslodavca da nastavi radni odnos" is an open
  term (`seriousNature`), determined by the employer and reviewed by the court. It is a property of
  the breach (`Breach`), so the same determination holds whatever the worker's family situation.
  Whether a court would count the pregnancy itself when weighing it is not modelled.
* Whether the breach is "teži" is fixed by the general act (čl. 97 st. 4): a fact (`listedSerious`).
* The procedural conditions of the permission (čl. 100 deadline, čl. 101 hearing) are encoded in
  its `scope`.
* Čl. 1 ("ako drugim zakonom … nije drugačije određeno") is an exception to both norms alike (no
  other law of the corpus is known to provide otherwise for this case).
-/

namespace BihLaw.Findings.Bih0054CrossCheck

open BihLaw

/-- The worker's breach of duty, as čl. 97 st. 1 and st. 4 describe it. -/
structure Breach where
  /-- the worker is responsible for it ("radnik je odgovoran") -/
  responsible : Bool
  /-- the collective agreement or pravilnik o radu lists it as a "teži prijestup" or "teža povreda
  radnih obaveza" (čl. 97 st. 4) -/
  listedSerious : Bool
  deriving Repr, DecidableEq

/-- A worker the employer considers dismissing. -/
structure Situation where
  /-- in an employment relationship with the employer under a contract of employment (čl. 4, 5) -/
  employed : Bool
  pregnant : Bool
  onMaternityLeave : Bool
  /-- using a right of čl. 63, 64 or 65 (half-time work, breastfeeding breaks) -/
  usingRights63to65 : Bool
  breach : Breach
  /-- within 60 days of learning the fact and one year of the breach (čl. 100) -/
  withinDeadline : Bool
  /-- the worker was allowed to answer the charges (čl. 101) -/
  defenceHeard : Bool
  /-- another law or an international treaty provides otherwise (čl. 1) -/
  otherLawOtherwise : Bool
  deriving Repr, DecidableEq

/-- What the employer does with the contract. -/
inductive Act where
  | keep
  | dismissWithNotice
  | dismissWithoutNotice
  deriving Repr, DecidableEq

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o radu",
    gazette := "Službene novine Federacije BiH 26/16, 89/18, 23/20 (odluka Ustavnog suda FBiH), 44/22, 39/24",
    article }

/-- čl. 97 st. 1: "takve prirode da ne bi bilo osnovano očekivati od poslodavca da nastavi radni
odnos". -/
def seriousNature : OpenTerm Breach :=
  { term := "takve prirode da ne bi bilo osnovano očekivati od poslodavca da nastavi radni odnos",
    source := src "čl. 97 st. 1",
    decidedBy := "the employer deciding on the dismissal, under review by the court (čl. 114)",
    why := "the law gives no criteria for when continuing the employment cannot reasonably be expected" }

/-- čl. 1: "ako drugim zakonom ili međunarodnim ugovorom nije drugačije određeno". -/
def otherLaw : Exception Situation :=
  { source := src "čl. 1", holds := fun s => s.otherLawOtherwise = true }

/-- čl. 60 st. 1. Conditions: a worker of the employer who is pregnant, on maternity leave
("korištenja porođajnog odsustva") or using a right of čl. 63–65. Duty: the employer may not
"otkazati ugovor o radu" (any dismissal, with or without notice). -/
def noDismissal : Norm Situation Act :=
  { source := src "čl. 60 st. 1",
    scope := fun s => s.employed = true ∧
      (s.pregnant = true ∨ s.onMaternityLeave = true ∨ s.usingRights63to65 = true),
    exceptions := [otherLaw],
    deontic := .duty fun _ c => c = .keep }

/-- čl. 97 st. 1 with st. 4, čl. 100 and čl. 101. Conditions: a worker "odgovoran za teži prijestup
ili za težu povredu radnih obaveza" (as the general act lists them), of a nature that continuing the
employment "ne bi bilo osnovano očekivati" (open term), within the deadline of čl. 100, the worker
heard (čl. 101). Permission: dismissal "bez obaveze poštivanja otkaznog roka". -/
def summaryDismissal : Norm Situation Act :=
  { source := src "čl. 97 st. 1",
    scope := fun s => s.employed = true ∧ s.breach.responsible = true ∧
      s.breach.listedSerious = true ∧ seriousNature.Holds s.breach ∧
      s.withinDeadline = true ∧ s.defenceHeard = true,
    exceptions := [otherLaw],
    deontic := .permission fun _ c => c = .dismissWithoutNotice }

/-- The breach of the witness: she is responsible, and the general act lists it as serious. -/
def theBreach : Breach := { responsible := true, listedSerious := true }

/-- The witness: a pregnant worker, responsible for a breach listed as serious, dismissed within
the deadline after a hearing; no other law provides otherwise. -/
def witness : Situation :=
  { employed := true, pregnant := true, onMaternityLeave := false, usingRights63to65 := false,
    breach := theBreach, withinDeadline := true, defenceHeard := true, otherLawOtherwise := false }

/-- The same worker, not pregnant and using none of the rights: only čl. 97 governs. -/
def notProtected : Situation := { witness with pregnant := false }

/-- A pregnant worker with no breach: only čl. 60 governs. -/
def noBreach : Situation :=
  { witness with breach := { responsible := false, listedSerious := false } }

theorem collide (h : Determined [seriousNature] theBreach) :
    Collide summaryDismissal noDismissal witness := by
  have hs : seriousNature.Holds theBreach := h seriousNature (List.Mem.head _)
  refine ⟨⟨⟨rfl, rfl, rfl, hs, rfl, rfl⟩, ?_⟩, ⟨⟨rfl, Or.inl rfl⟩, ?_⟩, .dismissWithoutNotice, rfl, ?_⟩
  · intro e he
    simp [summaryDismissal] at he
    subst he
    simp [otherLaw, witness]
  · intro e he
    simp [noDismissal] at he
    subst he
    simp [otherLaw, witness]
  · show ¬ (Act.dismissWithoutNotice = Act.keep)
    decide

/-- Neither norm's conditions contain the other's. The second half needs the determination only
for the breach, which `notProtected` shares with the witness. -/
theorem neither_more_specific (h : Determined [seriousNature] theBreach) :
    ¬ MoreSpecific noDismissal summaryDismissal ∧ ¬ MoreSpecific summaryDismissal noDismissal := by
  have hs : seriousNature.Holds theBreach := h seriousNature (List.Mem.head _)
  constructor
  · intro ⟨hsub, _⟩
    have := hsub noBreach ⟨rfl, Or.inl rfl⟩
    exact absurd this.2.1 (by decide)
  · intro ⟨hsub, _⟩
    have := hsub notProtected ⟨rfl, rfl, rfl, hs, rfl, rfl⟩
    rcases this.2 with h1 | h1 | h1 <;> exact absurd h1 (by decide)

/-- No rule settles one of two provisions of this act over the other when neither is more
specific: posterior does not order provisions of one act, superior does not reconcile, and
neither article has a priority clause. -/
theorem unsettled_of_incomparable {a b : Norm Situation Act}
    (hord : SameOrder a b) (hact : a.source.act = b.source.act)
    (hab : ¬ MoreSpecific a b) (hba : ¬ MoreSpecific b a)
    (hya : ∀ s, ¬ a.yields s) (hyb : ∀ s, ¬ b.yields s)
    (hoa : ∀ s, ¬ a.overrides s) (hob : ∀ s, ¬ b.overrides s) :
    ¬ Settled a b ∧ ¬ Settled b a := by
  have key : ∀ {x y : Norm Situation Act}, SameOrder x y → x.source.act = y.source.act →
      ¬ MoreSpecific x y → (∀ s, ¬ x.overrides s) → (∀ s, ¬ y.yields s) → ¬ Settled x y := by
    intro x y _ hxy hs hox hyy ⟨⟨β, hr, hp⟩, _⟩
    cases β with
    | specialis => exact hs hp.2.2
    | posterior => exact hp.2.2.1 hxy
    | superior => cases hr
    | express =>
      cases hp with
      | inl h => exact hyy _ h
      | inr h => exact hox _ h.1
  exact ⟨key hord hact hab hoa hyb, key (Eq.symm hord) (Eq.symm hact) hba hob hya⟩

/-- A pregnant worker responsible for a breach the general act lists as serious, heard and
dismissed within the deadline: if the employer (under the court's review) determines that the
breach makes continuing the employment unreasonable, čl. 97 st. 1 allows dismissal without notice,
while čl. 60 st. 1 forbids dismissing her during pregnancy. No priority rule decides between two
provisions of one act whose conditions overlap without either containing the other. -/
theorem conflict (h : Determined [seriousNature] theBreach) :
    GenuineConflict summaryDismissal noDismissal :=
  ⟨witness, collide h,
    unsettled_of_incomparable rfl rfl (neither_more_specific h).2 (neither_more_specific h).1
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Findings.Bih0054CrossCheck
