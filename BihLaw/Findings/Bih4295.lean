import BihLaw.Defeasible

/-!
# BIH-4295: returning a benefit after a change the beneficiary did not know of, Unsko-sanski kanton

Formalized in MH-3739. The federal side is read as in BIH-2139 (Kanton Sarajevo, certified).

* 14/09, the FBiH law amending the law on the basics of social protection, its own čl. 25: 'Lice kojem je isplaćeno novčano primanje prema ovom Zakonu a na koje nije imalo pravo, dužno
  je vratiti primljeni iznos ako je: 1. na osnovu netačnih podataka za koje je znalo ili moralo znati da su netačni, ili je na drugi protivpravni način ostvarilo novčano primanje koje
  mu … ne pripada ili je ostvarilo novčano primanje u većem iznosu nego što mu pripada; 2. ostvarilo novčano primanje zato što nije prijavilo nastale promjene koje utiču na gubitak,
  prestanak ili smanjenje obima nekog prava, a znalo je ili moralo znati za te promjene; 3. primilo novčani iznos veći od iznosa koji mu je određen rješenjem.'
* Unsko-sanski kanton (USK; 9/26, 13/26) čl. 118 st. 1: 'Korisnik prava po ovom Zakonu koji je ostvario primanje na koje nije imao pravo dužan je vratiti primljene iznose, ako je to
  pravo ostvario: a) na osnovu netačne izjave ili podataka za koje je korisnik znao ili morao znati da su netačni; b) na neki drugi nezakonit način ili u opsegu većem …; c) zbog toga
  što nije prijavio nastale promjene, odnosno okolnosti koje utiču na prestanak prava ili opseg njegovog korištenja.'
* Čl. 118 st. 2: no return 'nakon 24 mjeseca od dana … od kada su nastale promijenjene okolnosti'; st. 3 c): the centre may free the person of the whole amount. Čl. 117 st. 2: every
  change is to be reported within 15 days 'od dana nastale promjene', also without words on knowledge.

**Readings taken.**
* Čl. 25 is a closed list, as in BIH-2139: otherwise its words on knowledge would protect nobody. If it only imposed a duty in its cases, nothing collides (`no_collision_if_not_closed`).
* USK item c) means what it says: a change not reported, known or not. Item a) of the same paragraph asks for knowledge in words and item c) does not, and the period of čl. 117 st. 2 runs
  from the change. If 'nije prijavio' presupposed knowledge, nothing collides (`no_collision_if_knowledge_implied`).

On why the canton cannot add a case for a benefit the federal law gives: čl. 19 st. 2 of the law of 1999 leaves it conditions and use 'ukoliko to nije uređeno ovim zakonom'. That names the lower
norm as the unlawful one; the proof does not use it. USK items a) and b) are
not part of the collision: the witness gave true data, did nothing unlawful and had no right to any of the money.
-/

namespace BihLaw.Findings.Bih4295

open BihLaw

/-- Benefits paid to a beneficiary who had no right to any of the money. Amounts in fening. -/
structure Payment where
  /-- a right of the federal law of 1999, such as the permanent allowance (not one only the canton gives, čl. 19 st. 3) -/
  underFederalLaw : Bool
  /-- a right of the USK law -/
  underCantonalLaw : Bool
  /-- no right to the money -/
  undue : Bool
  /-- paid on wrong data the person knew or had to know were wrong, or obtained in another unlawful way -/
  wrongDataOrUnlawful : Bool
  /-- paid because a change that ended the right was not reported -/
  changeNotReported : Bool
  /-- the person knew or had to know of the change -/
  knewOfChange : Bool
  received : Nat
  setByDecision : Nat
  /-- months since the change -/
  monthsSinceChange : Nat
  /-- the centre freed the person of the whole amount (USK čl. 118 st. 3 c) -/
  freedByCentre : Bool
  deriving Repr

inductive Act where
  | giveBack
  | keep
  deriving DecidableEq, Repr

/-- The three cases of čl. 25, for a person to whom nothing belonged. -/
def ReturnCase (s : Payment) : Prop :=
  s.wrongDataOrUnlawful = true ∨ (s.changeNotReported = true ∧ s.knewOfChange = true) ∨ s.setByDecision < s.received

def federal : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o izmjenama i dopunama Zakona o osnovama socijalne zaštite, zaštite civilnih žrtava rata i zaštite porodice sa djecom"
    gazette := "Službene novine Federacije BiH 14/09", article := "čl. 25" }

def cantonal (a : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law
    act := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom"
    gazette := "Službeni glasnik Unsko-sanskog kantona 9/26 – prečišćeni tekst, 13/26", article := a }

/-- Čl. 25, what it says of the other cases on the closed reading: the money may be kept. Conditions encoded: a federal benefit, paid without a right, none of the three cases. -/
def mayKeep : Norm Payment Act :=
  { source := federal
    scope := fun s => s.underFederalLaw = true ∧ s.undue = true ∧ ¬ ReturnCase s
    deontic := .permission fun _ a => a = .keep }

/-- Čl. 25, the duty it states in words. -/
def returnInCases : Norm Payment Act :=
  { source := federal
    scope := fun s => s.underFederalLaw = true ∧ s.undue = true ∧ ReturnCase s
    deontic := .duty fun _ a => a = .giveBack }

/-- USK čl. 118 st. 1 c) (quoted above). Conditions encoded: a right of the USK law, no right to the money, paid because a change was not reported. Exceptions: st. 2 and st. 3 c). -/
def returnUnreported : Norm Payment Act :=
  { source := cantonal "čl. 118 st. 1 tač. c"
    scope := fun s => s.underCantonalLaw = true ∧ s.undue = true ∧ s.changeNotReported = true
    exceptions :=
      [{ source := cantonal "čl. 118 st. 2", holds := fun s => 24 < s.monthsSinceChange },
       { source := cantonal "čl. 118 st. 3 tač. c", holds := fun s => s.freedByCentre = true }]
    deontic := .duty fun _ a => a = .giveBack }

/-- Where they collide: an unreported change the person did not know of and did not have to know of. -/
theorem unknown_of_collide {s : Payment} (h : Collide mayKeep returnUnreported s) : s.changeNotReported = true ∧ s.knewOfChange = false := by
  have hc : s.changeNotReported = true := h.2.1.1.2.2
  refine ⟨hc, ?_⟩
  cases hk : s.knewOfChange with
  | false => rfl
  | true => exact absurd (Or.inr (Or.inl ⟨hc, hk⟩)) h.1.1.2.2

/-- Witness: a person of 70 in Bihać receives a permanent allowance of 100 KM a month (a figure for the example), paid as the decision set it. A member of the household began to earn
enough for both and hid it. After half a year the centre finds out and has not freed the person. -/
def witness : Payment :=
  { underFederalLaw := true, underCantonalLaw := true, undue := true, wrongDataOrUnlawful := false, changeNotReported := true, knewOfChange := false
    received := 10000, setByDecision := 10000, monthsSinceChange := 6, freedByCentre := false }

theorem witness_collides : Collide mayKeep returnUnreported witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by simp [ReturnCase, witness]⟩, ⟨⟨rfl, rfl, rfl⟩, ?_⟩, .keep, rfl, fun h => Act.noConfusion h⟩
  intro e he
  rcases List.mem_cons.1 he with h | h
  · subst h; exact (by decide : ¬ 24 < 6)
  · rcases List.mem_cons.1 h with h | h
    · subst h; exact fun h' => Bool.noConfusion h'
    · cases h

/-- None of the federal cases holds, so on the closed reading the money may be kept; the canton orders it returned. -/
theorem conflict : GenuineConflict mayKeep returnUnreported :=
  ⟨witness, witness_collides, unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-! ## Controls -/

/-- The reading not taken: čl. 25 only imposes a duty in its cases. -/
theorem no_collision_if_not_closed (s : Payment) : ¬ Collide returnInCases returnUnreported s :=
  fun ⟨_, _, h⟩ => h .giveBack ⟨rfl, rfl⟩

/-- The reading not taken: only who knew or had to know of a change can have failed to report it. -/
theorem no_collision_if_knowledge_implied (s : Payment) :
    ¬ Collide mayKeep { returnUnreported with scope := fun s => returnUnreported.scope s ∧ s.knewOfChange = true } s :=
  fun h => h.1.1.2.2 (Or.inr (Or.inl ⟨h.2.1.1.1.2.2, h.2.1.1.2⟩))

/-- For a right only the canton gives nothing collides. -/
theorem no_collision_for_cantonal_right (s : Payment) (h : s.underFederalLaw = false) : ¬ Collide mayKeep returnUnreported s :=
  fun hc => by have := hc.1.1.1; rw [h] at this; exact Bool.noConfusion this

/-- Once the centre has freed the person nothing collides. -/
theorem no_collision_once_freed (s : Payment) (h : s.freedByCentre = true) : ¬ Collide mayKeep returnUnreported s :=
  not_collide_of_defeated_right ⟨_, List.mem_cons_of_mem _ (List.mem_singleton.2 rfl), h⟩

end BihLaw.Findings.Bih4295
