import BihLaw.Defeasible

/-!
# BIH-2326, cross-check (MH-2155)

Made from the claim and the articles in `corpus/`, before the first formalization was opened.

A citizen of the Federation asks for release while criminal proceedings run under the code of Republika Srpska. The FBiH
citizenship law counts only proceedings under the codes of the Federation and of BiH (čl. 20 tač. b); the BiH law any proceedings
for an offence prosecuted ex officio (čl. 21 tač. b).

**Readings**

* One decision: the entity authorities decide on release from the citizenship of BiH under čl. 21 of the BiH law (its čl. 31
  st. 2), in the Federation the Federal Ministry of the Interior (FBiH law čl. 33 tač. d). Release from the citizenship of the
  Federation ends that of BiH too (FBiH law čl. 2 st. 2, BiH law čl. 27).
* FBiH law čl. 20, 'može biti odobren … i koji ispunjava sljedeće uvjete', allows the release of whoever meets its list. BiH law
  čl. 21, 'može biti odobren … koje ispunjava slijedeće uslove', forbids the release of whoever fails its own.
* The FBiH law does not give way in čl. 20. That the Ministry of Civil Affairs may send the ruling back (FBiH law čl. 36 st. 2,
  BiH law čl. 32 st. 2) is how the clash is put right in a single case; it does not make the permission narrower. The rulebook has
  the ministry apply the BiH law alongside (85/16 čl. 3 st. 2), but a bylaw cannot add a condition to čl. 20 of the law.
* 'U skladu s Krivičnim zakonom Federacije i Krivičnim zakonom Bosne i Hercegovine' names two codes; the certificate the rulebook
  asks for is on the 'krivičnim zakonima iz člana 20. tačka b)' (85/16 čl. 35 tač. d). A person living in the Federation can be
  tried under the code of Republika Srpska for an act done there.
* The second half of both points is about a person sentenced to prison. The witness was never sentenced, so 'ili' as an alternative
  or as a further condition gives the same result (`fails_on_either_reading`).

**After the comparison** (the first module was opened once this one was committed): added `conflict_any_reading`. The first module saw
that 'u skladu s Krivičnim zakonom Federacije' may also mean an act that is an offence by that code, wherever it is tried; the code
reaches a citizen of BiH for acts outside the Federation (Krivični zakon FBiH čl. 13 st. 2). Theft is an offence there too, so the
witness of `conflict` holds only on the first reading. The new theorem covers both.
-/

namespace BihLaw.Findings.Bih2326CrossCheck

/-- The code an offence is charged under. -/
inductive Code where
  | fbih
  | bih
  | rs
  | brcko
  deriving DecidableEq

/-- Criminal proceedings that are running. -/
structure Proceedings where
  code : Code
  /-- 'krivičnog djela koje se goni po službenoj dužnosti'. -/
  exOfficio : Bool

/-- Military obligations of the applicant. -/
inductive Military where
  | none
  | fulfilled
  | outstanding
  deriving DecidableEq

/-- An application of an adult for release. A child has its own articles (FBiH čl. 21, BiH čl. 22). -/
structure Application where
  citizenOfFederation : Bool
  /-- 'živi na teritoriji Federacije', and so of BiH. -/
  livesInFederation : Bool
  /-- 'živi na teritoriji Bosne i Hercegovine'. -/
  livesInBiH : Bool
  requested : Bool
  age : Nat
  proceedings : List Proceedings
  /-- Sentenced to prison by a court of the Federation. -/
  prisonInFederation : Bool
  /-- Sentenced to prison anywhere in BiH. -/
  prisonInBiH : Bool
  sentenceServed : Bool
  /-- Contributions, taxes and other dues set by final decisions are paid. -/
  duesPaid : Bool
  /-- 'steklo ili mu je garantirano' another citizenship. -/
  foreignCitizenship : Bool
  military : Military
  /-- The release would leave the person without any citizenship. -/
  wouldBeStateless : Bool

inductive Decision where
  | release
  | refuse
  deriving DecidableEq

def fbihSrc (article : String) : Source where
  jurisdiction := .fbih
  rank := .law
  act := "Zakon o državljanstvu Federacije Bosne i Hercegovine"
  gazette := "Službene novine Federacije BiH 34/16"
  article := article

def stateSrc (article : String) : Source where
  jurisdiction := .state
  rank := .law
  act := "Zakon o državljanstvu Bosne i Hercegovine"
  gazette := "Službeni glasnik BiH 22/16 (službeni prečišćeni tekst: 4/97, 13/99, 41/02, 6/03, 14/03, 82/05, 43/09, 76/09, 87/13)"
  article := article

/-- FBiH law čl. 20 tač. b): 'da protiv tog lica nije pokrenut krivični postupak zbog učinjenog krivičnog djela u skladu s Krivičnim
zakonom Federacije i Krivičnim zakonom Bosne i Hercegovine ili da je osuđeno na kaznu zatvora u Federaciji i da je tu kaznu
izdržalo'. -/
def FbihB (a : Application) : Prop :=
  (∀ p ∈ a.proceedings, p.code ≠ .fbih ∧ p.code ≠ .bih) ∨ (a.prisonInFederation = true ∧ a.sentenceServed = true)

/-- BiH law čl. 21 tač. b): 'da se protiv njega ne vodi krivični postupak zbog učinjenog krivičnog djela koje se goni po službenoj
dužnosti, ili ako je osuđen na kaznu zatvora u Bosni i Hercegovini, da tu kaznu izdržava' (read as: has served it). -/
def StateB (a : Application) : Prop :=
  (∀ p ∈ a.proceedings, p.exOfficio = false) ∧ (a.prisonInBiH = true → a.sentenceServed = true)

/-- FBiH law čl. 20: 'Državljaninu Federacije koji živi na teritoriji Federacije može biti odobren otpust iz državljanstva Federacije
na osnovu zahtjeva za otpust i koji ispunjava sljedeće uvjete: a) da ima 18 godina; b) …; c) da je izmirilo sve doprinose, poreze …;
d) da je steklo ili mu je garantirano sticanje državljanstva druge države.' Exception, čl. 17: not if the person would be left
without citizenship. The list has no condition on military obligations. -/
def fbihAllows : Norm Application Decision where
  source := fbihSrc "čl. 20 tač. b"
  scope a := a.citizenOfFederation = true ∧ a.livesInFederation = true ∧ a.requested = true ∧ 18 ≤ a.age ∧ FbihB a ∧
    a.duesPaid = true ∧ a.foreignCitizenship = true
  exceptions := [{ source := fbihSrc "čl. 17", holds := fun a => a.wouldBeStateless = true }]
  deontic := .permission fun _ _ => True

/-- BiH law čl. 21: 'Otpust iz državljanstva BiH može biti odobren na osnovu zahtjeva lica koje živi na teritoriji Bosne i
Hercegovine, koje ispunjava slijedeće uslove: a) da ima 18 godina; b) …; c) da je izmirio sve nužne doprinose, poreze …; d) da je
stekao ili mu je garantirano državljanstvo druge države; e) da je ispunio svoje vojne obaveze.' Who has no military obligations
meets e). -/
def stateRequires : Norm Application Decision where
  source := stateSrc "čl. 21 tač. b"
  scope a := a.livesInBiH = true ∧ a.requested = true
  deontic := .duty fun a c => c = .release →
    18 ≤ a.age ∧ StateB a ∧ a.duesPaid = true ∧ a.foreignCitizenship = true ∧ a.military ≠ .outstanding

/-- A resident of the Federation, never sentenced, tried for theft under the code of Republika Srpska (čl. 224 st. 1; only st. 2 needs a request, st. 4). -/
def witness : Application where
  citizenOfFederation := true
  livesInFederation := true
  livesInBiH := true
  requested := true
  age := 30
  proceedings := [{ code := .rs, exOfficio := true }]
  prisonInFederation := false
  prisonInBiH := false
  sentenceServed := false
  duesPaid := true
  foreignCitizenship := true
  military := .none
  wouldBeStateless := false

/-- An adult citizen lives in the Federation, has paid all dues, has another citizenship and no military obligations, and asks for
release. A trial for theft under the Krivični zakonik Republike Srpske, prosecuted ex officio, is running. The FBiH law allows the
release, for no proceedings run under the two codes it names; the BiH law forbids it. -/
theorem conflict : GenuineConflict fbihAllows stateRequires := by
  refine ⟨witness, ⟨⟨⟨rfl, rfl, rfl, by decide, Or.inl ?_, rfl, rfl⟩, ?_⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, .release, trivial, ?_⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  · simp [witness]
  · intro e he
    simp [fbihAllows] at he
    subst he
    simp [witness]
  · intro h
    have hb := (h rfl).2.1.1 { code := .rs, exOfficio := true } (by simp [witness])
    exact absurd hb (by decide)

/-- BiH law čl. 21 tač. b) with 'ili' as a plain alternative: no such proceedings, or a prison sentence that is being served. -/
def StateBAlternative (a : Application) : Prop :=
  (∀ p ∈ a.proceedings, p.exOfficio = false) ∨ (a.prisonInBiH = true ∧ a.sentenceServed = true)

/-- The witness fails the condition of the BiH law on that reading too. -/
theorem fails_on_either_reading : ¬ StateBAlternative witness := by
  simp [StateBAlternative, witness]

/-- The FBiH norm with `counts` for the proceedings that bar release under tač. b). -/
def fbihAllowsWith (counts : Proceedings → Prop) : Norm Application Decision :=
  { fbihAllows with
    scope := fun a => a.citizenOfFederation = true ∧ a.livesInFederation = true ∧ a.requested = true ∧ 18 ≤ a.age ∧
      ((∀ p ∈ a.proceedings, ¬ counts p) ∨ (a.prisonInFederation = true ∧ a.sentenceServed = true)) ∧
      a.duesPaid = true ∧ a.foreignCitizenship = true }

/-- Whatever the words of tač. b) count, one trial ex officio that they do not count is enough. On the reading 'an offence by the FBiH
or BiH code' such a trial is one under čl. 324 of the code of Republika Srpska (a person in charge of a budget user takes on
obligations beyond the funds available): neither of the two codes has that offence. -/
theorem conflict_any_reading (counts : Proceedings → Prop) (p : Proceedings) (hc : ¬ counts p) (he : p.exOfficio = true) :
    GenuineConflict (fbihAllowsWith counts) stateRequires := by
  refine ⟨{ witness with proceedings := [p] }, ⟨⟨⟨rfl, rfl, rfl, (by decide : 18 ≤ 30), Or.inl ?_, rfl, rfl⟩, ?_⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, .release, trivial, ?_⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩
  · intro q hq
    have hq' : q ∈ [p] := hq
    rw [List.mem_singleton.mp hq']
    exact hc
  · intro e hm
    simp [fbihAllowsWith, fbihAllows] at hm
    subst hm
    simp [witness]
  · intro h
    have hb : p.exOfficio = false := (h rfl).2.1.1 p (List.mem_singleton.mpr rfl)
    exact Bool.noConfusion (he.symm.trans hb)

end BihLaw.Findings.Bih2326CrossCheck
