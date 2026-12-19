import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0512: the head of the enforcement group issues the order for the sale of a debtor's seized lorry and the debtor appeals against it: the appeal is allowed, as it lies against every decision of the head but the third-party decision (Pravilnik o provođenju postupka prinudne naplate indirektnih poreza čl. 6 st. 2, with čl. 69 st. 1) vs no appeal may be lodged against the sale decision (Zakon o postupku prinudne naplate indirektnih poreza čl. 22 st. 2)

Zakon o postupku prinudne naplate indirektnih poreza (Službeni glasnik BiH 89/05, 62/11; the Parliamentary Assembly's
unofficial consolidated text of October 2016 in `corpus/`; no amending act after 62/11) and the Director's Pravilnik o
provođenju postupka prinudne naplate indirektnih poreza (Službeni glasnik BiH 35/20; no amendment), adopted under čl. 23
st. 3 of the law ('UIO je ovlašten da donosi propise za daljnje provođenje prinudne naplate indirektnih poreza',
preamble). MH-610 read the same two acts for BIH-0513 (`BihLaw/Findings/Bih0513.lean`). Formalized in MH-613.

Dates. The law was last amended by 62/11 and the rulebook 35/20 never: both texts have stood since 2020. The witness is
in 2026.

The texts, read whole.
* Law čl. 2 st. 4: 'Zakon o upravnom postupku Bosne i Hercegovine i opće odredbe upravnih propisa Bosne i Hercegovine ne
  primjenjuju se na postupke prinudne naplate.' Čl. 16 st. 2: 'Odluka o prodaji može se osporavati samo ako se smatra da
  je dužniku uručena pisana izjava o zapljeni …', on the grounds of čl. 14 st. 5. Čl. 22 ('Sankcije i pregled upravnih
  radnji') st. 2: 'Protiv naloga za prinudnu naplatu, pisane izjave o zapljeni i odluke o prodaji ne može se uložiti
  žalba. Protiv navedenih upravnih radnji mogu se uložiti prigovori u posebnim slučajevima i okolnostima propisanim u
  članu 9. stav (1), članu 11. stav (3) i članu 14. stav (5) ovog zakona.' St. 3: ten days for the objection. St. 6:
  'Izuzetno od stava (2) ovog člana, na rješenja o odbijanju uloženih prigovora može se uložiti žalba.'
* Rulebook čl. 6 ('Opći principi') st. 2: 'Na odluke šefa organizacione jedinice za prinudnu naplatu dozvoljena je
  žalba osim na odluku o zahtjevu za potraživanje prava treće strane propisanu odredbom člana 40. stav (1) ovog
  Pravilnika.' Čl. 40 st. 1: 'Odluku o zahtjevu za potraživanje prava treće strane donosi šef grupe za prinudnu naplatu
  u formi rješenja …'. Čl. 2 tač. b: the organisational units for enforcement are the Odsjek in the central office and
  the groups in the regional centres. Čl. 69 ('Nalog za prodaju') st. 1: 'Šef organizacione jedinice za prinudnu
  naplatu izdaje nalog za prodaju zaplijenjene imovine …'; st. 2: the order names the date, time and place of the sale;
  st. 4: it is served on the debtor; st. 6: the sale starts at least ten days after service; st. 7: 'nalog o prodaji'.
  The rulebook names no objection ('prigovor') anywhere.

Readings the proof rests on.
* **What 'odluke' in čl. 6 st. 2 covers (`Reading`).** Read by its words (`Reading.everyDecision`): every act by which
  the head decides, the sale order included. Both acts call the sale act a decision (the law: 'odluka o prodaji', čl. 16
  st. 2 and čl. 22 st. 2), and the rulebook calls even its rješenje on a third party's claim an 'odluka' issued 'u formi
  rješenja' (čl. 40 st. 1), so 'odluka' is the genus and the rješenje one of its forms. Read narrowly
  (`Reading.rjesenjaOnly`): 'odluke' are the head's rješenja only, and the sale order, which the law calls an 'upravna
  radnja' (čl. 22 st. 2), is not one; for this reading speaks that čl. 6 st. 2 excepts only the third-party rješenje and
  not the enforcement order and the seizure statement the law also shields, which a drafter meaning every act would have
  named. On it nothing collides (`no_collision_on_rjesenjaOnly`). The module proves the conflict on
  `Reading.everyDecision`.
* The rulebook's 'nalog za prodaju' (čl. 69) is the law's 'odluka o prodaji' (čl. 16 st. 2, čl. 22 st. 2): it is the act
  that orders the sale of the seized property, with its date and place, served on the debtor, and the rulebook has no
  other act deciding on the sale.
* 'ne može se uložiti žalba' (law) and 'dozvoljena je žalba' (rulebook) are read on the debtor's conduct: the law bars
  the appeal, the rulebook allows it. The law's objection (prigovor) is another remedy and is left out of the conduct.

Modelling choices.
* Situation: the act the debtor wants to challenge (its kind) and whether the head of the enforcement unit issued it.
  Conduct: whether the debtor lodges an appeal (žalba) against it.
* The third-party exception of čl. 6 st. 2 is an `Exception` (sourced to čl. 6 st. 2), though written in the same
  sentence, so the control shows which words remove the case.
* Bylaw against law, neither yields: `unsettled_of_rank_ne`.
-/

namespace BihLaw.Findings.Bih0512

/-- How 'odluke' in rulebook čl. 6 st. 2 is read. -/
inductive Reading where
  /-- Every act by which the head decides, orders included. -/
  | everyDecision
  /-- The head's rješenja only. -/
  | rjesenjaOnly
  deriving Repr, DecidableEq

/-- The act challenged. -/
inductive ActKind where
  /-- The order for the sale of seized property (rulebook čl. 69; the law's 'odluka o prodaji'). -/
  | saleOrder
  /-- The enforcement order ('nalog za prinudnu naplatu'). -/
  | enforcementOrder
  /-- The written seizure statement ('pisana izjava o zapljeni'). -/
  | seizureStatement
  /-- The rješenje on a third party's claim (rulebook čl. 40 st. 1). -/
  | thirdPartyRjesenje
  /-- Any other rješenje of the head. -/
  | otherRjesenje
  deriving Repr, DecidableEq

/-- An act of the enforcement procedure the debtor wants to challenge. -/
structure Challenge where
  kind : ActKind
  /-- Issued by the head of the organisational unit for enforcement (rulebook čl. 2 tač. b). -/
  byHead : Bool
  deriving Repr

/-- What the debtor does. -/
structure Remedy where
  /-- He lodges an appeal (žalba). -/
  appeals : Bool
  deriving DecidableEq, Repr

def lawSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o postupku prinudne naplate indirektnih poreza",
    gazette := "Službeni glasnik BiH 89/05, 62/11", article }

def rulebookSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Pravilnik o provođenju postupka prinudne naplate indirektnih poreza",
    gazette := "Službeni glasnik BiH 35/20", article }

/-- Law čl. 22 st. 2: "Protiv naloga za prinudnu naplatu, pisane izjave o zapljeni i odluke o prodaji ne može se uložiti
žalba."

Conditions encoded: the act is the enforcement order, the seizure statement or the sale decision. Compliant: no appeal. -/
def noAppeal : Norm Challenge Remedy :=
  { source := lawSrc "čl. 22 st. 2"
    scope := fun s => s.kind = .enforcementOrder ∨ s.kind = .seizureStatement ∨ s.kind = .saleOrder
    deontic := .duty fun _ a => a.appeals = false }

/-- Rulebook čl. 6 st. 2, the exception: "… osim na odluku o zahtjevu za potraživanje prava treće strane propisanu
odredbom člana 40. stav (1) ovog Pravilnika." -/
def thirdPartyException : Exception Challenge :=
  { source := rulebookSrc "čl. 6 st. 2"
    holds := fun s => s.kind = .thirdPartyRjesenje }

/-- Rulebook čl. 6 st. 2: "Na odluke šefa organizacione jedinice za prinudnu naplatu dozvoljena je žalba …", with
čl. 69 st. 1: "Šef organizacione jedinice za prinudnu naplatu izdaje nalog za prodaju zaplijenjene imovine …".

Conditions encoded: an act of the head; on `Reading.everyDecision` any kind, on `Reading.rjesenjaOnly` a rješenje.
Exception: the third-party rješenje. Allowed: the debtor appeals. -/
def appealAllowed (r : Reading) : Norm Challenge Remedy :=
  { source := rulebookSrc "čl. 6 st. 2"
    scope := fun s => s.byHead = true ∧
      (r = .everyDecision ∨ s.kind = .thirdPartyRjesenje ∨ s.kind = .otherRjesenje)
    exceptions := [thirdPartyException]
    deontic := .permission fun _ a => a.appeals = true }

/-- Witness: the sale order the head of the enforcement group issued. -/
def witness : Challenge := { kind := .saleOrder, byHead := true }

theorem collide : Collide noAppeal (appealAllowed .everyDecision) witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl (Or.inr (Or.inr rfl)), ⟨⟨rfl, Or.inl rfl⟩, ?_⟩, ⟨true⟩, rfl, ?_⟩
  · intro e he
    simp only [appealAllowed, List.mem_singleton] at he
    subst he
    simp [thirdPartyException, witness]
  · intro h
    exact Bool.noConfusion h

/-- The witness in words: in May 2026 the head of the Grupa za prinudnu naplatu of a regional centre of the UIO issues
the order for the sale of a debtor's seized lorry (rulebook čl. 69 st. 1), naming the date and place of the auction, and
serves it on the debtor; the debtor lodges an appeal against it. Rulebook čl. 6 st. 2: an appeal lies against the
head's decisions, the third-party decision alone excepted, so the appeal is allowed. Law čl. 22 st. 2: no appeal may be
lodged against the sale decision (only the objection of st. 2–3). The rulebook allows what the law forbids. It is a
bylaw of the law and neither yields, so no reconciling rule decides (*lex superior* names the law). -/
theorem conflict : GenuineConflict noAppeal (appealAllowed .everyDecision) :=
  ⟨witness, collide, unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- On `Reading.rjesenjaOnly` nothing collides: the acts the law shields are no rješenja. -/
theorem no_collision_on_rjesenjaOnly (s : Challenge) :
    ¬ Collide noAppeal (appealAllowed .rjesenjaOnly) s := by
  intro ⟨⟨hl, _⟩, ⟨⟨_, hr⟩, _⟩, _⟩
  rcases hr with hr | hr | hr
  · exact Reading.noConfusion hr
  · rcases hl with hl | hl | hl <;> rw [hl] at hr <;> exact ActKind.noConfusion hr
  · rcases hl with hl | hl | hl <;> rw [hl] at hr <;> exact ActKind.noConfusion hr

/-- Control: on the stated reading the enforcement order and the seizure statement, where the head issues them, collide
too: čl. 6 st. 2 excepts neither. -/
theorem collide_enforcementOrder : Collide noAppeal (appealAllowed .everyDecision)
    { kind := .enforcementOrder, byHead := true } := by
  refine ⟨Norm.applies_of_no_exceptions rfl (Or.inl rfl), ⟨⟨rfl, Or.inl rfl⟩, ?_⟩, ⟨true⟩, rfl, ?_⟩
  · intro e he
    simp only [appealAllowed, List.mem_singleton] at he
    subst he
    simp [thirdPartyException]
  · intro h
    exact Bool.noConfusion h

/-- Control: the third-party rješenje is outside the law's bar and excepted by the rulebook; nothing collides. -/
theorem no_collision_thirdParty (r : Reading) (s : Challenge) (h : s.kind = .thirdPartyRjesenje) :
    ¬ Collide noAppeal (appealAllowed r) s :=
  not_collide_of_defeated_right ⟨thirdPartyException, List.mem_singleton.2 rfl, h⟩

/-- Control: another rješenje of the head is outside the law's bar; nothing collides. -/
theorem no_collision_otherRjesenje (r : Reading) (s : Challenge) (h : s.kind = .otherRjesenje) :
    ¬ Collide noAppeal (appealAllowed r) s := by
  intro ⟨⟨hl, _⟩, _⟩
  rcases hl with hl | hl | hl <;> rw [h] at hl <;> exact ActKind.noConfusion hl

/-- Control: an act the head did not issue is outside čl. 6 st. 2; nothing collides. -/
theorem no_collision_not_by_head (r : Reading) (s : Challenge) (h : s.byHead = false) :
    ¬ Collide noAppeal (appealAllowed r) s := by
  intro ⟨_, ⟨⟨hb, _⟩, _⟩, _⟩
  rw [h] at hb
  exact Bool.noConfusion hb

end BihLaw.Findings.Bih0512
