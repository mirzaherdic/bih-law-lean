import BihLaw.Defeasible

/-!
# BIH-3853, cross-check (MH-2592)

Second formalization, written without reading `BihLaw.Findings.Bih3853` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-2592 and the text in `corpus/`.

**Zakon o krivičnom postupku Brčko distrikta BiH, čl. 418** (who else has a right to compensation):

* st. 1 lists four heads: a) detained and not convicted; b) served more than the sentence after a reopening; c) "licu koje je usljed pogreške ili nezakonitog rada organa neosnovano lišeno slobode ili je zadržano duže u pritvoru …";
  d) detained longer than the sentence. St. 2 adds a person deprived of liberty without legal ground.
* st. 3, first sentence: "Naknada štete ne pripada licu koje je svojim nedopuštenim postupcima prouzrokovalo lišenje slobode." It names no head and no measure of the fault. The second sentence adds further bars "u slučajevima iz
  stava 1. tačke a)" only, so the first speaks of all heads.

**European Convention, čl. 5 st. 5**: "Svako ko je bio žrtva hapšenja ili lišavanja slobode protivno odredbama ovog člana ima pravo
na obeštećenje." Čl. 5 st. 1 wants one of the listed cases and "u skladu sa zakonom propisanim postupkom": a detention beyond the time
domestic law allows is contrary to it. Nothing is said about the victim's own conduct.

**Domestic time limit** (čl. 139 st. 1, 2 and 4): the police bring the person to the prosecutor within 24 hours at the latest (longer for terrorism), or release them.

**Covenant on Civil and Political Rights, čl. 9 st. 5** (Aneks I tač. 7 of the Constitution of BiH): "Svako lice koje je žrtva hapšenja ili pritvora ima pravo na
naknadu štete." Used in `conflict_covenant`.

**Readings.**

* The person's conduct can bring about the deprivation of liberty while the authority's breach makes it unlawful: st. 3 asks only that the conduct
  caused "lišenje slobode", not its unlawfulness. `no_conflict_if_sole_cause` is the other reading.
* "Naknada štete ne pripada" denies compensation as such. If it only closed the claim of this chapter and left another route open, both norms
  could be honoured: `no_conflict_if_other_route`. The act names no other route.
* The Convention's right is limited here to victims who suffered damage, in favour of no collision.
-/

namespace BihLaw.Findings.Bih3853CrossCheck

open BihLaw

/-- The heads of čl. 418 st. 1 and st. 2. -/
inductive Head where
  /-- st. 1 a: detained, no conviction followed -/
  | notConvicted
  /-- st. 1 b: a lighter sanction after a reopening -/
  | servedTooMuch
  /-- st. 1 c: error or unlawful work of an authority, or kept too long -/
  | authorityError
  /-- st. 1 d: detention longer than the sentence -/
  | longerThanSentence
  /-- st. 2: deprived of liberty without legal ground -/
  | noLegalGround
  deriving DecidableEq

/-- One person's deprivation of liberty, and the claim for compensation. -/
structure Situation where
  /-- the head the person's case falls under, if any -/
  head : Option Head
  /-- "svojim nedopuštenim postupcima" the person caused the deprivation of liberty (st. 3) -/
  ownConductCausedIt : Bool
  /-- the case is one of those čl. 5 st. 1 a to f of the Convention lists -/
  listedCase : Bool
  /-- hours in police custody before being brought to the prosecutor -/
  hoursToProsecutor : Nat
  /-- the longest time the law allows for that -/
  hoursAllowed : Nat
  /-- another breach of čl. 5 of the Convention -/
  otherBreach : Bool
  /-- the person suffered damage by it -/
  damage : Bool

/-- What the State pays, in fening: on the claim of this chapter, and in any other way. -/
structure Decision where
  chapter : Nat
  otherRoute : Nat

/-- Deprived of liberty "protivno odredbama ovog člana": outside the listed cases, against the procedure prescribed by law (kept beyond the
time limit), or otherwise. -/
def ContraryToArticle5 (s : Situation) : Prop :=
  s.listedCase = false ∨ s.hoursAllowed < s.hoursToProsecutor ∨ s.otherBreach = true

def procedureLaw : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Zakon o krivičnom postupku Brčko distrikta Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 33/13 (prečišćeni tekst), 27/14, 3/19, 16/20", article := "čl. 418 st. 3" }

def conventionSource : Source :=
  { jurisdiction := .state, rank := .law, act := "Konvencija za zaštitu ljudskih prava i osnovnih sloboda",
    gazette := "Službeni glasnik BiH 6/99 (text read: Council of Europe / European Court of Human Rights, Bosnian translation)",
    article := "čl. 5 st. 5" }

/-- čl. 418 st. 3, first sentence: whoever has a case under st. 1 or 2 and caused the deprivation of liberty by their own improper conduct gets no
compensation. -/
def noCompensation : Norm Situation Decision :=
  { source := procedureLaw,
    scope := fun s => s.head.isSome = true ∧ s.ownConductCausedIt = true,
    deontic := .duty fun _ d => d.chapter = 0 ∧ d.otherRoute = 0 }

/-- Convention čl. 5 st. 5: every victim of a deprivation of liberty contrary to čl. 5 is compensated, by whatever route. In force for BiH since
12 July 2002. `outranks`: Ustav BiH čl. II st. 2, "Ovi akti imaju prioritet nad svim ostalim zakonima"; čl. II st. 6 binds every court and
authority, those of the entities too. -/
def rightToCompensation : Norm Situation Decision :=
  { source := conventionSource, enacted := 20020712,
    scope := fun s => ContraryToArticle5 s ∧ s.damage = true,
    outranks := fun src => src.rank = .law,
    deontic := .duty fun _ d => 0 < d.chapter + d.otherRoute }

/-- A suspect gave the police a false name and ran, and was arrested for that; the police kept them 40 hours before bringing them to the
prosecutor, where the law allows 24. -/
def witness : Situation :=
  { head := some .authorityError, ownConductCausedIt := true, listedCase := true, hoursToProsecutor := 40, hoursAllowed := 24,
    otherBreach := false, damage := true }

theorem witness_contrary : ContraryToArticle5 witness := Or.inr (Or.inl (by decide))

theorem collide : Collide noCompensation rightToCompensation witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨witness_contrary, rfl⟩, ?_⟩
  intro d ⟨h, hc⟩
  have hpos : 0 < d.chapter + d.otherRoute := hc
  rw [h.1, h.2] at hpos
  exact Nat.lt_irrefl _ hpos

/-- The Convention's norm has priority (*lex superior*), which does not make the lower one harmless. -/
theorem convention_superior : PrevailsBy .superior rightToCompensation noCompensation :=
  ⟨Or.inr (Or.inr rfl), fun h => h⟩

/-- The norms stand in different legal orders and neither gives way by its words; the Convention binds the authorities of the District. The witness is
the suspect of `witness`: the law denies what the Convention gives. -/
theorem conflict : GenuineConflict noCompensation rightToCompensation :=
  ⟨witness, collide, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

def covenantSource : Source :=
  { jurisdiction := .state, rank := .law, act := "Međunarodni pakt o građanskim i političkim pravima",
    gazette := "Službeni list SFRJ – Međunarodni ugovori 7/71 (text read: UN Mission in Kosovo, Bosnian translation)",
    article := "čl. 9 st. 5" }

/-- Covenant on Civil and Political Rights, čl. 9 st. 5. The translation read leaves out "nezakonitog"; the scope asks for unlawfulness, as
the claim does and in favour of no collision. No priority is set. -/
def covenantRight : Norm Situation Decision :=
  { source := covenantSource,
    scope := fun s => (s.listedCase = false ∨ s.hoursAllowed < s.hoursToProsecutor) ∧ s.damage = true,
    deontic := .duty fun _ d => 0 < d.chapter + d.otherRoute }

/-- The same suspect under the Covenant. -/
theorem conflict_covenant : GenuineConflict noCompensation covenantRight :=
  ⟨witness, ⟨collide.1, Norm.applies_of_no_exceptions rfl ⟨Or.inr (by decide), rfl⟩, collide.2.2⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-! ## Controls -/

/-- st. 3 read as closing only the claim of this chapter. -/
def noClaimOfThisChapter : Norm Situation Decision :=
  { noCompensation with deontic := .duty fun _ d => d.chapter = 0 }

/-- On that reading compensation by another route honours both norms, in every situation. -/
theorem no_conflict_if_other_route : ¬ GenuineConflict noClaimOfThisChapter rightToCompensation := by
  intro ⟨_, hg, _⟩
  exact hg.2.2 ⟨0, 1⟩ ⟨rfl, Nat.lt_succ_self 0⟩

/-- st. 3 read as covering only a deprivation of liberty the person alone brought about, with no breach by an authority. -/
def noCompensationSoleCause : Norm Situation Decision :=
  { noCompensation with scope := fun s => (s.head.isSome = true ∧ s.ownConductCausedIt = true) ∧ ¬ ContraryToArticle5 s }

/-- On that reading no situation falls under both norms. -/
theorem no_conflict_if_sole_cause : ¬ GenuineConflict noCompensationSoleCause rightToCompensation := by
  intro ⟨_, hg, _⟩
  exact hg.1.1.2 hg.2.1.1.1

/-- A lawful detention that ended in an acquittal: only the procedure law speaks, and nothing collides. -/
theorem no_collision_if_lawful (s : Situation) (h : ¬ ContraryToArticle5 s) :
    ¬ Collide noCompensation rightToCompensation s :=
  fun hc => h hc.2.1.1.1

end BihLaw.Findings.Bih3853CrossCheck
