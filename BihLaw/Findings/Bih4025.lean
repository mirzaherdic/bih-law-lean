import BihLaw.Defeasible

/-!
# BIH-4025: appeal against the withdrawal of free legal aid in Unsko-sanski kanton

Zakon o pružanju besplatne pravne pomoći (Službeni glasnik Unsko-sanskog kantona 22/12, 3/16, 7/24; no official consolidated text, amendments applied in the corpus):

* Čl. 16 st. 1: 'Besplatnu pravnu pomoć podnosiocu zahtjeva neće se pružiti ili će biti uskraćena: a) ako nisu ispunjeni kriteriji iz člana 13. …, b) ako se radi o neopravdanom
  vođenju postupka, c) ako se radi o zloupotrebi prava …'; st. 2: so too for violent or insulting conduct towards the staff.
* Čl. 16 st. 3: 'U slučaju iz stava (1) i (2) ovog člana, direktor Zavoda će rješenjem odbiti ili uskratiti dalje pružanje pravne pomoći.'
* Čl. 16 st. 4: 'Rješenja iz stava (3) ovog člana su konačna i protiv njih nije dopuštena žalba, ali se može pokrenuti upravni spor …'
* Čl. 19 st. 1: 'O zahtjevu za pružanje besplatne pravne pomoći, i o otkazivanju odobrene pravne pomoći odlučuje rukovodilac nadležnog organa rješenjem …'
* Čl. 19 st. 2: 'Protiv rješenja iz stava (1) ovog člana korisnik ima pravo uložiti žalbu u roku od osam dana od dana prijema rješenja.'
* Čl. 4 st. 1 d): 'Korisnik besplatne pravne pomoći je svako fizičko lice kojem je odobrena besplatna pravna pomoć'.

**What the result turns on.** The two paragraphs are of one act and no clause orders them, so only *lex specialis* could:

1. 'Korisnik' as defined (`conflict`): čl. 19 st. 2 does not reach a refused applicant, čl. 16 st. 4 does; čl. 19 alone reaches the other decisions. The conditions cross.
2. 'Korisnik' as anyone the decision addresses (`settled_if_any_addressee`): čl. 16 st. 4 is strictly narrower and prevails. For it: čl. 19 st. 1 names the decision on the request,
   st. 4 speaks of the 'nezadovoljna stranka', and čl. 14 st. 4 calls an applicant 'korisnik' too.
3. 'Korisnik' as defined, but čl. 16 st. 4 compared only for the decisions both reach, the withdrawals (`settled_if_withdrawals_compared`): again narrower, and prevails.

'Uskratiti dalje pružanje' (čl. 16) and 'otkazivanje odobrene pravne pomoći' (čl. 19) are read as one decision: each ends aid already granted.
-/

namespace BihLaw.Findings.Bih4025

open BihLaw

inductive Kind where
  | grant
  | refusal
  /-- Aid already granted is ended ('uskratiti dalje pružanje', 'otkazivanje odobrene pravne pomoći'). -/
  | withdrawal
  deriving DecidableEq, Repr

/-- A decision of the director of the Institute on free legal aid. -/
structure Decision where
  kind : Kind
  /-- It rests on a ground of čl. 16 st. 1 or 2. -/
  groundOfArt16 : Bool
  deriving DecidableEq, Repr

/-- What the addressee does against it. -/
inductive Step where
  /-- An appeal to the minister within eight days of receipt. -/
  | appeals
  /-- An administrative dispute at once. -/
  | sues
  deriving DecidableEq, Repr

def law (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law, act := "Zakon o pružanju besplatne pravne pomoći"
    gazette := "Službeni glasnik Unsko-sanskog kantona 22/12, 3/16, 7/24", article := article }

/-- 'Korisnik' (čl. 4 st. 1 d): aid was granted to the addressee, by this decision or before it. -/
def Beneficiary (s : Decision) : Prop := s.kind = .grant ∨ s.kind = .withdrawal

/-- Čl. 16 st. 4 with st. 1 to 3 (quoted above): a refusal or withdrawal on a ground of st. 1 or 2. No appeal. -/
def noAppeal : Norm Decision Step :=
  { source := law "čl. 16 st. 4"
    scope := fun s => (s.kind = .refusal ∨ s.kind = .withdrawal) ∧ s.groundOfArt16 = true
    deontic := .duty fun _ c => c ≠ .appeals }

/-- Čl. 19 st. 2 with st. 1 (quoted above), 'korisnik' as čl. 4 st. 1 d) defines it: a decision on the request or on ending the aid, addressed to a person to whom aid was
granted. An appeal is allowed. -/
def appeal : Norm Decision Step :=
  { source := law "čl. 19 st. 2"
    scope := Beneficiary
    deontic := .permission fun _ c => c = .appeals }

/-- Witness: aid was granted; the director withdraws it for abuse, because the beneficiary did not report a change of circumstances (čl. 16 st. 1 c, st. 6). -/
def witness : Decision := { kind := .withdrawal, groundOfArt16 := true }

/-- An applicant is refused for an unjustified lawsuit: čl. 16 only. -/
def refused : Decision := { kind := .refusal, groundOfArt16 := true }

/-- Aid is granted, and the beneficiary is not content with the decision (say, with its extent): čl. 19 only. -/
def granted : Decision := { kind := .grant, groundOfArt16 := false }

/-- The beneficiary whose aid is withdrawn for abuse may appeal under čl. 19 and may not under čl. 16. With 'korisnik' as defined the conditions cross; one act, no clause. -/
theorem conflict : GenuineConflict appeal noAppeal := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl (Or.inr rfl),
    Norm.applies_of_no_exceptions rfl ⟨Or.inr rfl, rfl⟩, .appeals, rfl, fun h => h rfl⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := granted) (Or.inl rfl) ?_)
      (not_moreSpecific_of (t := refused) ⟨Or.inl rfl, rfl⟩ ?_)
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩
  · simp [noAppeal, granted]
  · simp [appeal, Beneficiary, refused]

/-- Reading 2: 'korisnik' is anyone the decision addresses. -/
def appealOfAnyone : Norm Decision Step := { appeal with scope := fun _ => True }

/-- Control: on reading 2 čl. 16 st. 4 is strictly narrower and prevails: no appeal. -/
theorem settled_if_any_addressee : Settled noAppeal appealOfAnyone :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ _ => trivial, granted, trivial, by simp [noAppeal, granted]⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Reading 3: čl. 16 st. 4 taken only for withdrawals. -/
def noAppealOfWithdrawal : Norm Decision Step :=
  { noAppeal with scope := fun s => s.kind = .withdrawal ∧ s.groundOfArt16 = true }

/-- Control: on reading 3 čl. 16 st. 4 prevails too, although 'korisnik' is read as defined. -/
theorem settled_if_withdrawals_compared : Settled noAppealOfWithdrawal appeal :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => Or.inr h.1, granted, Or.inl rfl, by simp [noAppealOfWithdrawal, granted]⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih4025
