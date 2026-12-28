import BihLaw.Defeasible

/-!
# BIH-3059 (rejected): a certificate of registration of work refused: a written ruling (state Zakon o upravnom postupku čl. 163 st. 3, 197 st. 2) vs the reason told orally and a note in the file (rulebook on foreigners čl. 50 st. 9)

Decided in MH-2692.

**The laws.** Zakon o strancima čl. 77 st. 6: the Service's unit issues the certificate 'na zahtjev poslodavca ili stranca'. The law says nothing of a refusal, so its čl. 4 st. 1 applies the Zakon o upravnom postupku ("ZUP"). Whatever the certificate is, a refusal is a ruling: for a
certificate of facts čl. 162 st. 6 ('dužni su o tome donijeti posebno rješenje') or čl. 163 st. 3 ('rješenje o odbijanju zahtjeva donosi i stranci dostavlja u roku od osam dana'); for a permission to work čl. 193 st. 1. Čl. 197 st. 2: 'Rješenje se donosi pismeno.' The oral form of
čl. 204 is only for matters 'u kojima se udovoljava zahtjevu stranke'.

**The rulebook**, čl. 50 st. 9: 'Podnosiocu zahtjeva se usmeno saopštava razlog neizdavanja potvrde o prijavi rada o čemu se sačinjava službena zabilješka u spisu predmeta.'

**Why nothing collides.** St. 9 says how the *reason* is told. It does not say that no ruling is made, nor that the oral notice stands in for one. What it leaves out the ZUP governs (Zakon o strancima čl. 4 st. 1). A unit that tells the reason, notes it and serves a written ruling
honours both (`both_honoured`).

**The reading not taken**: the oral notice is the whole form of the refusal. For it: the rulebook says 'rješenjem' or 'zaključkom' where it means one (čl. 78, 79, 80), and a note with oral notice is the form of ZUP čl. 204. Then the conflict would be genuine (`conflict_if_exclusive`). But
a bylaw's silence is not a rule against its law. That practice may follow the other reading is a matter of applying the law, not a contradiction of the texts.
-/

namespace BihLaw.Findings.Bih3059

open BihLaw

/-- A request for a certificate of registration of work. -/
structure Request where
  /-- filed by the employer or the foreigner with the Service (čl. 77 st. 6) -/
  filed : Bool
  /-- a ground of rulebook čl. 50 st. 9 first sentence: not certain that the work is of čl. 77 st. 1 or 2, or the stay and work do not fit the stated purpose -/
  refused : Bool
  /-- the aliens law lays down another form of the refusal (it does not) -/
  aliensLawOtherwise : Bool
  deriving Repr

/-- What the unit does. -/
structure Acts where
  /-- issues the certificate -/
  issues : Bool
  /-- makes a written ruling of refusal and serves it within eight days -/
  writtenRuling : Bool
  /-- tells the applicant the reason orally -/
  tellsReason : Bool
  /-- makes an official note of that in the file -/
  note : Bool
  deriving Repr

def zup (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o upravnom postupku",
    gazette := "Službeni glasnik BiH 29/02, 12/04, 88/07, 93/09, 41/13, 53/16", article }

def rulebook (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Pravilnik o ulasku i boravku stranaca",
    gazette := "Službeni glasnik BiH 25/16, 83/22, 57/24", article }

/-- Zakon o strancima čl. 4 st. 1: the ZUP applies 'osim ako ovim zakonom nije drugačije propisano'. -/
def aliensLaw : Exception Request :=
  { source := { jurisdiction := .state, rank := .law, act := "Zakon o strancima",
                gazette := "Službeni glasnik BiH 88/15, 34/21, 63/23", article := "čl. 4 st. 1" }
    holds := fun s => s.aliensLawOtherwise = true }

/-- ZUP čl. 163 st. 3 with čl. 197 st. 2 (quoted above): a refused request is answered by a written ruling, served. -/
def ruling : Norm Request Acts :=
  { source := zup "čl. 163 st. 3, čl. 197 st. 2"
    scope := fun s => s.filed = true ∧ s.refused = true
    exceptions := [aliensLaw]
    deontic := .duty fun _ c => c.writtenRuling = true }

/-- Rulebook čl. 50 st. 9: the certificate 'se neće izdati', the reason is told orally and noted. -/
def oralReason : Norm Request Acts :=
  { source := rulebook "čl. 50 st. 9"
    scope := fun s => s.filed = true ∧ s.refused = true
    deontic := .duty fun _ c => c.issues = false ∧ c.tellsReason = true ∧ c.note = true }

/-- The reason told and noted, and the ruling served. -/
def full : Acts := { issues := false, writtenRuling := true, tellsReason := true, note := true }

/-- One conduct honours both, whatever the request. -/
theorem both_honoured (s : Request) : ¬ Collide ruling oralReason s :=
  fun h => h.2.2 full ⟨rfl, rfl, rfl, rfl⟩

theorem not_genuine : ¬ GenuineConflict ruling oralReason :=
  fun ⟨s, h⟩ => both_honoured s h.1

/-- The reading not taken: the oral notice takes the place of a ruling. -/
def oralOnly : Norm Request Acts :=
  { oralReason with
    deontic := .duty fun _ c => c.issues = false ∧ c.tellsReason = true ∧ c.note = true ∧ c.writtenRuling = false }

/-- Control: on that reading the rulebook would forbid what the law orders. -/
theorem conflict_if_exclusive : GenuineConflict ruling oralOnly := by
  refine ⟨⟨true, true, false⟩, ⟨⟨⟨rfl, rfl⟩, ?_⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, ?_⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩
  · intro e he
    rw [List.mem_singleton.1 he]
    exact Bool.noConfusion
  · intro c ⟨h, _, _, _, h'⟩
    exact Bool.noConfusion (h.symm.trans h')

end BihLaw.Findings.Bih3059
