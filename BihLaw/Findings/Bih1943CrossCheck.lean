import BihLaw.Defeasible

/-!
# BIH-1943, second formalization (MH-1746): when is the end of the Federation's citizenship entered?

Written without sight of the first module, from the claim in MH-1746 and the texts in `corpus/fbih/`: the rulebook on entering
the citizenship of the Federation (85/16, 38/22, 26/25) čl. 1–17, 35, 36, 45, 47, 57, 60, 63–74; Zakon o državljanstvu Federacije
(34/16), whole; Zakon o matičnim knjigama (ZMK, 37/12, 80/14) čl. 2, 39, 42, 48; Zakon o upravnom postupku (ZUP) čl. 13; Zakon o upravnim
sporovima (ZUS) čl. 1, 2, 9, 14, 18.

* **Rulebook čl. 70 st. 2**: "Kada rješenje o prestanku državljanstva Federacije iz člana 69. ovog pravilnika postane pravosnažno,
  Federalno ministarstvo po službenoj dužnosti primjerak tog rješenja dostavlja matičnoj službi općine i grada radi upisa prestanak
  državljanstva u matičnu knjigu rođenih, odnosno knjigu državljana za to lice." Čl. 69 covers release ('otpust') and an
  international agreement.
* **Law čl. 39 st. 4**: "… a za prestanak državljanstva Federacije iz člana 16. stav (1) tačka b) ovog zakona upisuje se kada se
  rješenje o prestanku državljanstva uruči (dostavi) stranci prema članu 25. ovog zakona." Čl. 16 tač. b is release.
* **Law čl. 25 st. 1**: "Državljanstvo Federacije prestaje danom uručenja (dostave) rješenja o prestanku državljanstva Federacije
  licu na koje se rješenje odnosi."

**Service and finality are different days.** The ministry's decision is 'konačno', without appeal, but an administrative dispute may
be brought (law čl. 38 st. 2, rulebook čl. 69 st. 3), within 30 days of service (ZUS čl. 18 st. 2; the ombudsman and the
attorney's office, not served, within 60: st. 3). A decision is 'pravomoćno' when neither an appeal nor a dispute can be brought
against it (ZUP čl. 13). So it becomes final more than 30 days after service at the earliest (`final_after`).

**Readings.**

* 'Upisuje se kada se rješenje … uruči': service is what sets off the entry. The first half of the same sentence has
  acquisition entered 'na osnovu pravomoćnog rješenja', so the law here chose service over finality on purpose. How fast the registrar
  must act is not said; `enterOnService g` allows `g` days, and the conflict holds for every `g` up to 30 (`conflict_grace`).
  If the words only meant 'not before service', an entry after finality would honour both (`no_collision_if_only_not_before`).
* 'Kada … postane pravosnažno … dostavlja … radi upisa' fixes when the decision goes to the registry for the entry: not before it is
  final. The entry is made on the decision that the registrar has (ZMK čl. 39 st. 1), and the way it reaches the registrar is this copy.
  A registrar who entered the change on the party's own copy would act outside the way the rulebook lays down, so `enteredOn` is
  never before `sentOn`.

**The other acts.** ZMK čl. 48 has bodies send the registrar acts for a later entry within 15 days of finality: a general rule of an
earlier law, which the later and special čl. 39 st. 4 of the law on citizenship displaces for release. Law čl. 36 st. 1 (the
decision takes effect 60 days after it is sent to the Ministry of Civil Affairs) bears on when the decision is served, not on the gap
between service and finality. Neither removes the collision.

**Rank.** The rulebook was issued under čl. 48 of the law. *Lex superior* points to the law and does not settle.
-/

namespace BihLaw.Findings.Bih1943CrossCheck

/-- The grounds on which the citizenship ends (law čl. 16). -/
inductive Ground where
  /-- tač. a: 'odricanjem', decided by the Ministry of Civil Affairs -/
  | renunciation
  /-- tač. b: 'otpustom' -/
  | release
  /-- tač. c: 'oduzimanjem', decided by the Ministry of Civil Affairs -/
  | deprivation
  /-- tač. d: 'međunarodnim sporazumom' -/
  | agreement
  deriving DecidableEq

/-- A decision ending the citizenship. Days are counted from any fixed day. -/
structure Decision where
  ground : Ground
  /-- it is served on the person (law čl. 25 st. 1), not published because the residence is unknown (st. 2) -/
  servedInPerson : Bool
  servedOn : Nat
  /-- days after the 30 of ZUS čl. 18 st. 2 until no dispute can be brought any more, or a dispute has ended (0: none) -/
  extraDays : Nat

/-- The first day on which no administrative dispute can be brought (ZUP čl. 13, ZUS čl. 18 st. 2). -/
def Decision.finalOn (s : Decision) : Nat := s.servedOn + 31 + s.extraDays

theorem final_after (s : Decision) : s.servedOn + 30 < s.finalOn := by
  unfold Decision.finalOn; omega

/-- What the authorities do. The registrar enters the end of the citizenship on the decision sent (ZMK čl. 39 st. 1). -/
structure Handling where
  /-- the Federal Ministry sends the decision to the registry -/
  sentOn : Nat
  enteredOn : Nat
  entry_on_decision : sentOn ≤ enteredOn

/-- Rulebook čl. 70 st. 2 with čl. 69: a decision on release or under an agreement goes to the registry for the entry once it is
final, not before. In force 29. 10. 2016. -/
def sendWhenFinal : Norm Decision Handling :=
  { source :=
      { jurisdiction := .fbih, rank := .bylaw
        act := "Pravilnik o postupku, dokaznim sredstvima i načinu upisa državljanstva Federacije Bosne i Hercegovine u matičnu knjigu rođenih i matičnu knjigu državljana"
        gazette := "Službene novine Federacije BiH 85/16, 38/22, 26/25"
        article := "čl. 70 st. 2" }
    enacted := 20161029
    scope := fun s => s.ground = .release ∨ s.ground = .agreement
    deontic := .duty fun s c => s.finalOn ≤ c.sentOn }

/-- Law čl. 39 st. 4 with čl. 16 tač. b and čl. 25 st. 1: the end by release is entered when the decision is served, here within
`g` days of service. In force 5. 5. 2016. -/
def enterOnService (g : Nat) : Norm Decision Handling :=
  { source :=
      { jurisdiction := .fbih, rank := .law
        act := "Zakon o državljanstvu Federacije Bosne i Hercegovine"
        gazette := "Službene novine Federacije BiH 34/16"
        article := "čl. 39 st. 4; čl. 25 st. 1" }
    enacted := 20160505
    scope := fun s => s.ground = .release ∧ s.servedInPerson = true
    deontic := .duty fun s c => s.servedOn ≤ c.enteredOn ∧ c.enteredOn ≤ s.servedOn + g }

/-- Every release served on the person is a collision, as long as the registrar has no more than 30 days. -/
theorem collide_of_release {g : Nat} (hg : g ≤ 30) (s : Decision) (h : s.ground = .release)
    (hp : s.servedInPerson = true) : Collide sendWhenFinal (enterOnService g) s := by
  refine ⟨Norm.applies_of_no_exceptions rfl (Or.inl h), Norm.applies_of_no_exceptions rfl ⟨h, hp⟩, ?_⟩
  intro c ⟨h₁, _, h₂⟩
  have h₁ : s.finalOn ≤ c.sentOn := h₁
  have h₂ : c.enteredOn ≤ s.servedOn + g := h₂
  have := final_after s
  have := c.entry_on_decision
  omega

theorem unsettled (g : Nat) :
    ¬ Settled sendWhenFinal (enterOnService g) ∧ ¬ Settled (enterOnService g) sendWhenFinal :=
  unsettled_of_rank_ne (a := sendWhenFinal) (b := enterOnService g)
    (by intro h; cases h) (fun h => h) (fun h => h)

/-- A citizen living in Tuzla is released from the citizenship; the decision is served on day 100 and nobody goes to court. -/
def witness : Decision := ⟨.release, true, 100, 0⟩

theorem conflict_grace {g : Nat} (hg : g ≤ 30) : GenuineConflict sendWhenFinal (enterOnService g) :=
  ⟨witness, collide_of_release hg witness rfl rfl, unsettled g⟩

/-- **Rulebook čl. 70 st. 2 against law čl. 39 st. 4.** The law has the end of the citizenship entered on the day the decision is
served, when it also ends; the rulebook sends the decision for entry only once it is final, 31 days later at the earliest. -/
theorem conflict : GenuineConflict sendWhenFinal (enterOnService 0) := conflict_grace (Nat.zero_le _)

/-- The law is the one to apply. -/
theorem law_prevails : PrevailsBy .superior (enterOnService 0) sendWhenFinal :=
  ⟨Or.inl ⟨rfl, by change Rank.Above .law .bylaw; decide⟩, fun h => h⟩

/-! ## Controls -/

/-- The end by an international agreement is outside čl. 39 st. 4: nothing collides. -/
theorem no_collision_agreement (g : Nat) (s : Decision) (h : s.ground = .agreement) :
    ¬ Collide sendWhenFinal (enterOnService g) s :=
  fun hc => Ground.noConfusion (h.symm.trans hc.2.1.1.1)

/-- The reading not taken: 'kada se uruči' as 'not before service'. -/
def notBeforeService : Norm Decision Handling :=
  { enterOnService 0 with deontic := .duty fun s c => s.servedOn ≤ c.enteredOn }

theorem no_collision_if_only_not_before (s : Decision) : ¬ Collide sendWhenFinal notBeforeService s :=
  fun h => h.2.2 ⟨s.finalOn, s.finalOn, Nat.le_refl _⟩
    ⟨Nat.le_refl s.finalOn, by change s.servedOn ≤ s.finalOn; have := final_after s; omega⟩

end BihLaw.Findings.Bih1943CrossCheck
