import BihLaw.Findings.Bih3398

/-!
# BIH-4500: external breast prosthesis and special bra after an amputation, only for a woman (Kanton Sarajevo, Uredba 22/20 čl. 48 st. 1) vs no different treatment by sex in health care (state Zakon o zabrani diskriminacije čl. 2, 6)

Formalized in MH-3810, in the shape of BIH-2707. The result rests on the two open terms of čl. 5 of the state law. The first part (`Pair`, `byDecree`, `equalTreatment`, `genuine`) is shared with BIH-4502.

**The decree orders a refusal, it is not merely silent.** Čl. 5 st. 3: the insured person has the right to the devices of the List 'na osnovu medicinske indikacije … u skladu s ovom uredbom'; čl. 48 st. 1 names the 'Osiguranom licu ženskog pola'.
The institute decides by the Zakon o upravnom postupku (FBiH Zakon o zdravstvenom osiguranju čl. 63), whose čl. 4 st. 1 binds it to decide 'na osnovu zakona i drugih propisa'. An inference; `no_collision_if_only_a_right` shows the other reading.

**The List (E 2, rows 1 and 2)** gives the indication 'Nakon amputacije dojke' and no sex. It is part of the decree (čl. 1 st. 3), but čl. 48 is the article on this very device and is narrower, so its words decide. On the other reading nothing
collides (`no_collision_if_list_decides`).

**Čl. 7, approval by way of exception.** For 'specifičnih medicinskih indikacija' the director 'izuzetno … može' approve devices 'koja nisu predviđena ovom uredbom', on a proposal of the Commission and as funds allow. The prosthesis is a device the
decree does provide for, so on its words čl. 7 does not reach it. The model still lets the exception work where it is open (`byException`); in the witness it is not. If it were open to every man after the operation, the institute could treat
both alike (`no_collision_if_exception_open`).

**Funds.** Čl. 2 st. 2: the rights are used up to the planned sums, then there is a waiting list. An exception of the decree's norm; the witness is a year with money left.

**Priority.** A cantonal decree against a state law: two legal orders, so neither *specialis* nor *posterior* reaches across, and the decree has no clause that gives way (čl. 6 st. 1 yields to a higher act only on the time of prior insurance). ZZD
čl. 24 st. 1 puts the state law first 'u postupcima po ovom zakonu'; a decision on a device is no such proceeding.

**ZZD čl. 5.** Both sentences are exceptions. `proportionate` supposes that the measure falls under the list (tač. a names women among the groups for temporary special measures).

**Modelling choices.** Who acts: the institute, on the claims of a woman and a man who are alike but for their sex. Both devices of čl. 48 st. 1 go together; the prosthesis alone is enough for the difference.
-/

namespace BihLaw.Findings.Bih4500

open BihLaw BihLaw.Findings.Bih3398

/-! ## Two claimants for one device under the decree -/

/-- Who is given the device: the claimant the decree favours, and the other one. -/
structure Pair where
  favoured : Bool
  other : Bool
  deriving Repr

def decreeSource (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .bylaw, act := "Uredba o obimu, uslovima i načinu ostvarivanja prava osiguranih lica Kantona Sarajevo na medicinska sredstva",
    gazette := "Službene novine Kantona Sarajevo 22/20, 30/21, 42/22, 48/22, 21/23, 1/24, 39/26", article := article }

section Frame

variable {S : Type}

/-- The decree for one device. A claimant who meets the article's conditions is given it; one who does not may be given it only by the exception of čl. 7, where that is open. Exception: čl. 2 st. 2 ('Ukoliko se prije isteka fiskalne godine
utroše planirana sredstva može se formirati lista čekanja'). -/
def byDecree (article : String) (enacted : Nat) (favoured other byException fundsSpent : S → Prop) : Norm S Pair :=
  { source := decreeSource article
    enacted := enacted
    scope := fun _ => True
    exceptions := [{ source := decreeSource "čl. 2 st. 2", holds := fundsSpent }]
    deontic := .duty fun s c =>
      (favoured s → c.favoured = true) ∧ (c.favoured = true → favoured s ∨ byException s) ∧
      (other s → c.other = true) ∧ (c.other = true → other s ∨ byException s) }

/-- ZZD čl. 2 st. 1: 'svako različito postupanje uključujući svako isključivanje, ograničavanje ili davanje prednosti … starosna dob … spola'; st. 2: 'primjenjuje se na sve javne organe'; čl. 3 st. 1: 'u sličnim situacijama'; čl. 6: 'svih javnih
tijela na nivou … kantona' and 'pravnih lica s javnim ovlaštenjima', tač. d 'zdravstvene zaštite, uključujući dostupnost zaštite i liječenja'. Two claimants alike but for the ground are treated alike; every case of a situation type it is used
with is such a pair. Exceptions: čl. 5, both sentences. -/
def equalTreatment (S : Type) : Norm S Pair :=
  { source := stateSource "čl. 2 st. 1 i 2, čl. 3 st. 1, čl. 6 tač. d"
    enacted := 20090805
    scope := fun _ => True
    exceptions := [{ source := stateSource "čl. 5", holds := fun s => (justified S).Holds s },
      { source := stateSource "čl. 5 tač. a do h", holds := fun s => (proportionate S).Holds s }]
    deontic := .duty fun _ c => c.favoured = c.other }

theorem equal_applies {s : S} (h1 : ¬ (justified S).Holds s) (h2 : ¬ (proportionate S).Holds s) : (equalTreatment S).applies s := by
  refine ⟨trivial, ?_⟩
  intro e he hh
  simp only [equalTreatment, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl
  · exact h1 hh
  · exact h2 hh

variable {article : String} {enacted : Nat} {favoured other byException fundsSpent : S → Prop}

/-- One claimant meets the article's conditions, the other does not, the exception of čl. 7 is not open and money is left: the two norms collide and no rule decides. -/
theorem genuine (s : S) (h1 : ¬ (justified S).Holds s) (h2 : ¬ (proportionate S).Holds s) (hf : favoured s) (ho : ¬ other s)
    (he : ¬ byException s) (hm : ¬ fundsSpent s) :
    GenuineConflict (byDecree article enacted favoured other byException fundsSpent) (equalTreatment S) := by
  refine ⟨s, ⟨⟨trivial, ?_⟩, equal_applies h1 h2, ?_⟩, unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩
  · intro e hmem hh
    simp only [byDecree, List.mem_cons, List.not_mem_nil, or_false] at hmem
    subst hmem
    exact hm hh
  · intro c ⟨⟨hgive, _, _, honly⟩, heq⟩
    have heq' : c.favoured = c.other := heq
    exact (honly (heq' ▸ hgive hf)).elim ho he

/-- Where both meet the conditions, or neither does, nothing collides. -/
theorem no_collision_of_iff (s : S) (h : favoured s ↔ other s) :
    ¬ Collide (byDecree article enacted favoured other byException fundsSpent) (equalTreatment S) s := by
  intro ⟨_, _, hc⟩
  by_cases hf : favoured s
  · exact hc ⟨true, true⟩ ⟨⟨fun _ => rfl, fun _ => Or.inl hf, fun _ => rfl, fun _ => Or.inl (h.1 hf)⟩, rfl⟩
  · exact hc ⟨false, false⟩ ⟨⟨fun k => absurd k hf, fun k => Bool.noConfusion k, fun k => absurd (h.2 k) hf, fun k => Bool.noConfusion k⟩, rfl⟩

/-- Where čl. 7 is open to both, the institute can give the device to both and honour both norms. -/
theorem no_collision_of_exception (s : S) (h : byException s) :
    ¬ Collide (byDecree article enacted favoured other byException fundsSpent) (equalTreatment S) s :=
  fun hc => hc.2.2 ⟨true, true⟩ ⟨⟨fun _ => rfl, fun _ => Or.inr h, fun _ => rfl, fun _ => Or.inr h⟩, rfl⟩

/-- When the year's money is spent, both wait (čl. 2 st. 2) and nothing collides. -/
theorem no_collision_of_funds_spent (s : S) (h : fundsSpent s) :
    ¬ Collide (byDecree article enacted favoured other byException fundsSpent) (equalTreatment S) s :=
  not_collide_of_defeated_left ⟨_, List.mem_cons_self _ _, h⟩

/-- If a court finds the difference justified, or a proportionate measure of the list, nothing collides with any norm on the two claimants. -/
theorem no_collision_of_excepted (a : Norm S Pair) (s : S) (h : (justified S).Holds s ∨ (proportionate S).Holds s) :
    ¬ Collide a (equalTreatment S) s := by
  rcases h with h | h
  · exact not_collide_of_defeated_right ⟨_, List.mem_cons_self _ _, h⟩
  · exact not_collide_of_defeated_right ⟨_, List.mem_cons_of_mem _ (List.mem_cons_self _ _), h⟩

/-- The reading not taken: the decree only gives rights to those who meet the conditions and orders no refusal of the others. -/
def onlyARight (article : String) (enacted : Nat) (favoured other byException fundsSpent : S → Prop) : Norm S Pair :=
  { byDecree article enacted favoured other byException fundsSpent with
    deontic := .duty fun s c => (favoured s → c.favoured = true) ∧ (other s → c.other = true) }

/-- On that reading an institute that gives the device to both honours both norms. -/
theorem no_collision_if_only_a_right (s : S) :
    ¬ Collide (onlyARight article enacted favoured other byException fundsSpent) (equalTreatment S) s :=
  fun hc => hc.2.2 ⟨true, true⟩ ⟨⟨fun _ => rfl, fun _ => rfl⟩, rfl⟩

end Frame

/-! ## The breast prosthesis -/

/-- What the woman (`favoured`) and the man (`other`) have in common; both claim the prosthesis and the bra. -/
structure TwoPatients where
  /-- 'kome je izvršena amputacija dojke', with the proposal of the specialist the List asks for -/
  amputated : Bool
  /-- prior insurance of čl. 6 st. 1 (or an exemption of st. 2), and no injury at work, for which the employer pays (st. 3) -/
  insured : Bool
  /-- The Commission of čl. 7 has proposed the device by way of exception, and the director may approve it. -/
  byException : Bool
  /-- 'utroše planirana sredstva' (čl. 2 st. 2) -/
  fundsSpent : Bool
  deriving Repr

/-- The conditions of čl. 48 st. 1 that do not look at sex; with čl. 6. -/
def medical (s : TwoPatients) : Prop := s.amputated = true ∧ s.insured = true

/-- Čl. 48 st. 1: 'Osiguranom licu ženskog pola, kome je izvršena amputacija dojke, odobrava se'. The woman meets the article by the medical conditions, the man never does. In force 19 June 2020; no amendment touched it. -/
def prosthesis : Norm TwoPatients Pair :=
  byDecree "čl. 48 st. 1" 20200619 medical (fun _ => False) (fun s => s.byException = true) (fun s => s.fundsSpent = true)

/-- Both after the amputation of a breast, insured for years; an ordinary case, early in the year. -/
def witness : TwoPatients := { amputated := true, insured := true, byException := false, fundsSpent := false }

/-- The witness in words: a woman and a man, both insured in Kanton Sarajevo for years, have each lost a breast to an operation for cancer, and the surgeon proposes the external prosthesis to both. Čl. 48 gives it to her and not to him, and no
proposal by way of exception was made. The state law binds the institute and forbids it to treat them differently because of sex, unless a court finds the difference justified or proportionate under čl. 5. Whatever the institute decides breaks
one of the two. -/
theorem conflict (h1 : ¬ (justified TwoPatients).Holds witness) (h2 : ¬ (proportionate TwoPatients).Holds witness) :
    GenuineConflict prosthesis (equalTreatment TwoPatients) :=
  genuine witness h1 h2 ⟨rfl, rfl⟩ (fun h => h) (fun h => Bool.noConfusion h) (fun h => Bool.noConfusion h)

/-! ## Controls -/

/-- If a court finds that čl. 5 excepts the difference, nothing collides. -/
theorem no_collision_if_excepted (s : TwoPatients) (h : (justified TwoPatients).Holds s ∨ (proportionate TwoPatients).Holds s) :
    ¬ Collide prosthesis (equalTreatment TwoPatients) s :=
  no_collision_of_excepted _ s h

/-- Where the exception of čl. 7 is open, nothing collides. -/
theorem no_collision_if_exception_open (s : TwoPatients) (h : s.byException = true) : ¬ Collide prosthesis (equalTreatment TwoPatients) s :=
  no_collision_of_exception s h

/-- The reading not taken: the indication of the List (E 2), which names no sex, decides for both. -/
theorem no_collision_if_list_decides (s : TwoPatients) :
    ¬ Collide (byDecree "Lista E, 2, red. br. 1 i 2" 20200619 medical medical (fun s => s.byException = true) (fun s => s.fundsSpent = true))
      (equalTreatment TwoPatients) s :=
  no_collision_of_iff s Iff.rfl

end BihLaw.Findings.Bih4500
