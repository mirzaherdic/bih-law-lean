import BihLaw.Defeasible

/-!
# BIH-1885: biometric data given for an identity card: used only to carry out the identity card law (state Zakon o ličnoj karti čl. 25 st. 1) vs used for a travel document (Agency instruction 83/13 čl. 2 st. 2)

Formalized in MH-1383, after the Agency's law was read. Identity card law ("ZLK"): Službeni glasnik BiH 32/01 to 18/12. Agency law ("ZA"): 56/08.

* ZLK čl. 25 st. 1: 'Organi ovlašteni za vođenje i održavanje centralne, entitetskih i mjesnih evidencija u članu 22. mogu prikupljati, obrađivati, pohranjivati i
  koristiti lične podatke iz evidencije jedino u svrhu provođenja ovog zakona, ako zakonom nije drugačije propisano.' The data: photograph, signature, prints
  (čl. 6 st. 1 tač. 8 to 10, čl. 23 st. 1 tač. a). The Agency keeps the central register (čl. 22 st. 1).
* Instruction čl. 2 st. 2: 'Ukoliko je podnosilac zahtjeva za putnu ispravu u proteklih 36 mjeseci … podnio zahtjev za putnu ispravu ili ličnu kartu Bosne i
  Hercegovine ne treba ponovo akvizirati biometrijske podatke, već se koriste postojeći.' St. 3: not where the applicant has changed and is sent to have them taken.

**What a law 'provides otherwise'.** Each is an exception here, read widely:

* ZLK čl. 24 st. 1: 'Agencija može obezbijediti podatke iz centralne evidencije nadležnom organu kako bi on izvršavao svoje dužnosti propisane Zakonom.' The
  'nadležni organ' is the authority that issues identity cards (čl. 7 st. 1). If 'Zakonom' means any law, its duty to issue passports is covered.
* ZA čl. 9 st. 3: transfer 'vrši se prema zahtjevu u skladu sa sljedećim pravilima': tač. a, to the source authority of the data ('izvorni organ odgovarajućih
  podataka'); tač. b, to a receiving authority 'koji je izričito zakonski ovlašten'; tač. c, to one 'koji nije u mogućnosti izvršavati svoje zakonske obaveze bez
  pristupa traženim podacima'.

So where a cantonal ministry of the interior issues both documents, nothing is claimed (`no_collision_for_card_authority`). A consulate issues passports (law on
travel documents čl. 15) but no identity cards. It is not the source authority of the card data, no law read authorises it to use them, and it can take the
prints itself, for which it needs no stored data.

**The reading not taken.** ZA čl. 9 st. 1 orders 'nesmetan pristup, prijenos i razmjenu podataka' between the competent authorities. Read alone it would open every
register to each of them (`no_collision_if_free_exchange`). St. 3 then has nothing to rule on, so st. 1 is read with it.

**The law on personal data** (12/25; it came into the corpus after MH-1383, and was compared in MH-1713). Čl. 8 st. 1 tač. a and čl. 11 st. 2 tač. a let the person
consent to a further use of biometric data, an exception here. Otherwise čl. 57a st. 1 asks for a law. The law it replaced (49/06) is not in the corpus.

**Priority.** A bylaw against a law: *lex superior* names the law and does not settle. 'Ako zakonom nije drugačije propisano' yields to laws only.
-/

namespace BihLaw.Findings.Bih1885

open BihLaw

/-- An application for a travel document by a person whose stored biometric data come only from an application for an identity card. -/
structure Application where
  /-- months since the application for the identity card -/
  monthsSinceCard : Nat
  /-- the authority that issues the travel document also issues identity cards (ZLK čl. 7 st. 1) -/
  cardAuthority : Bool
  /-- a law expressly authorises it to use the identity card data -/
  expresslyAuthorised : Bool
  /-- it cannot do its legal duty without the stored data -/
  cannotDoWithout : Bool
  /-- the applicant expressly consented to this use of the data -/
  consented : Bool
  /-- the applicant has changed considerably or for good and is sent to have the data taken -/
  sentForChange : Bool
  deriving Repr

/-- Where the biometric data of the travel document come from. -/
inductive Origin where
  | identityCardRegister
  | takenNow
  deriving DecidableEq, Repr

def cardLaw (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o ličnoj karti državljana Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 32/01, 16/02, 32/07, 53/07, 56/08, 18/12", article }

def agencyLaw (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Zakon o Agenciji za identifikacione dokumente, evidenciju i razmjenu podataka Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 56/08", article }

def instructionSource (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Uputstvo o načinu uzimanja biometrijskih podataka u postupku izdavanja putnih isprava",
    gazette := "Službeni glasnik BiH 83/13", article }

/-- The laws that provide otherwise (quoted above). -/
def otherwiseProvided : List (Exception Application) :=
  [{ source := cardLaw "čl. 24 st. 1", holds := fun a => a.cardAuthority = true },
   { source := agencyLaw "čl. 9 st. 3 tač. a", holds := fun a => a.cardAuthority = true },
   { source := agencyLaw "čl. 9 st. 3 tač. b", holds := fun a => a.expresslyAuthorised = true },
   { source := agencyLaw "čl. 9 st. 3 tač. c", holds := fun a => a.cannotDoWithout = true },
   { source := { jurisdiction := .state, rank := .law, act := "Zakon o zaštiti ličnih podataka", gazette := "Službeni glasnik BiH 12/25",
                 article := "čl. 11 st. 2 tač. a" }
     holds := fun a => a.consented = true }]

/-- ZLK čl. 25 st. 1 (quoted above): the data of the identity card registers. Issuing a travel document does not carry out the ZLK. It yields to laws only. -/
def onlyForCards (es : List (Exception Application)) : Norm Application Origin :=
  { source := cardLaw "čl. 25 st. 1"
    enacted := 20020127
    scope := fun _ => True
    exceptions := es
    yields := fun s => s.jurisdiction = .state ∧ s.rank = .law ∧ s.act ≠ "Zakon o ličnoj karti državljana Bosne i Hercegovine"
    deontic := .duty fun _ o => o ≠ .identityCardRegister }

/-- Instruction čl. 2 st. 2 (quoted above): the identity card was applied for in the last 36 months. Exception: st. 3. -/
def useExisting : Norm Application Origin :=
  { source := instructionSource "čl. 2 st. 2"
    enacted := 20131105
    scope := fun a => a.monthsSinceCard ≤ 36
    exceptions := [{ source := instructionSource "čl. 2 st. 3", holds := fun a => a.sentForChange = true }]
    deontic := .duty fun _ o => o = .identityCardRegister }

/-- A woman who applied for an identity card a year ago applies for her first passport at a consulate. -/
def witness : Application :=
  { monthsSinceCard := 12, cardAuthority := false, expresslyAuthorised := false, cannotDoWithout := false, consented := false
    sentForChange := false }

theorem collide : Collide (onlyForCards otherwiseProvided) useExisting witness := by
  refine ⟨⟨trivial, ?_⟩, ⟨(by decide : 12 ≤ 36), ?_⟩, fun o h => h.1 h.2⟩
  · intro e he
    simp only [onlyForCards, otherwiseProvided, List.mem_cons, List.not_mem_nil, or_false] at he
    rcases he with rfl | rfl | rfl | rfl | rfl <;> simp [witness]
  · intro e he
    simp only [useExisting, List.mem_cons, List.not_mem_nil, or_false] at he
    subst he
    simp [witness]

/-- The witness in words: a woman applied for an identity card a year ago. She now lives abroad and applies at the consulate, which can take prints, for her first
passport. The instruction has the photograph, prints and signature of the identity card used. The identity card law lets the Agency use them only to carry out
that law, and no law read opens them to a consulate. -/
theorem conflict : GenuineConflict (onlyForCards otherwiseProvided) useExisting :=
  ⟨witness, collide, unsettled_of_rank_ne (by simp [onlyForCards, useExisting, cardLaw, instructionSource])
    (fun h => absurd h.2.1 (by simp [useExisting, instructionSource])) (fun h => h)⟩

/-! ## Controls -/

/-- Where the authority also issues identity cards, the laws may allow the use, and nothing is claimed. -/
theorem no_collision_for_card_authority (a : Application) (h : a.cardAuthority = true) :
    ¬ Collide (onlyForCards otherwiseProvided) useExisting a :=
  fun hc => hc.1.2 _ (List.mem_cons_self ..) h

/-- The reading not taken: ZA čl. 9 st. 1 alone opens every register to every competent authority. -/
def freeExchange : Exception Application := { source := agencyLaw "čl. 9 st. 1", holds := fun _ => True }

theorem no_collision_if_free_exchange (a : Application) : ¬ Collide (onlyForCards [freeExchange]) useExisting a :=
  fun hc => hc.1.2 _ (List.mem_cons_self ..) trivial

end BihLaw.Findings.Bih1885
