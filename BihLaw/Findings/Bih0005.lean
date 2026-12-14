import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0005: no certificates on facts in official records (čl. 158 st. 4) vs 'posebni dokazi' of changed facts (čl. 164 st. 2)

Zakon o upravnom postupku of the Federation of BiH (Službene novine Federacije BiH 2/98, 48/99,
61/22; the 2022 amendment wrote čl. 158 st. 4). Rejected candidate, proved here (MH-268).

čl. 164 st. 2 does not let the official choose to ask the party: it obliges the official to do one of two
things, "službena osoba **će** tražiti da stranka podnese posebne dokaze … **ili će** ih organ sam
pribaviti". Read so, it is a duty with two alternatives, and the second (the authority obtains the
evidence itself) is exactly what čl. 158 st. 4 sentence 2 requires for facts kept in official
records ("Podaci o tim činjenicama pribavljaju se po službenoj dužnosti"). One conduct honours
both in every situation: the norms never collide (`not_genuine`), so no priority rule is needed.

The candidate's own reading (čl. 164 st. 2 as a permission to ask the party for a fresh
certificate) is not encoded. It cannot be settled by *lex specialis* in Lean: čl. 158 st. 4 is
not narrower than čl. 164 st. 2 (it covers every fact kept in official records, in any
procedure, changed or not), and *lex posterior* does not order provisions of one consolidated act
(`docs/method.md`). So the rejection rests on the duty reading, which is the grammar of the
sentence ('će … ili će').
-/

namespace BihLaw.Findings.Bih0005

/-- A fact the authority must establish when deciding in an administrative procedure (čl. 1
st. 1 and 3: an authority or an institution with public powers deciding an administrative
matter). -/
structure Fact where
  /-- The fact was already established by the competent authority or is attested in a public
  document (čl. 164 st. 2 sentence 1). -/
  attested : Bool
  /-- The decision concerns the acquisition or loss of a right ('sticanje ili gubljenje prava'). -/
  acquisitionOrLoss : Bool
  /-- It is likely that the fact has changed since ('vjerovatnoća da su se … naknadno
  izmijenile'). -/
  likelyChanged : Bool
  /-- Special regulations require the fact to be proved specially ('na osnovu posebnih propisa
  treba posebno dokazati'). -/
  specialProofRequired : Bool
  /-- Authorities or institutions of čl. 1 st. 3 keep official records of the fact. -/
  inOfficialRecords : Bool
  deriving Repr

/-- What the official does about the fact. -/
inductive Step where
  /-- Takes it as proved on the strength of the earlier finding or public document. -/
  | takeAsProved
  /-- Requires the party to obtain a certificate or other public document on it. -/
  | partyCertificate
  /-- Requires the party to submit other evidence of it. -/
  | partyOtherEvidence
  /-- Obtains the evidence or data itself ('organ sam pribavi', 'po službenoj dužnosti'). -/
  | exOfficio
  deriving Repr, DecidableEq

def source (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o upravnom postupku",
    gazette := "Službene novine Federacije BiH 2/98, 48/99, 61/22", article }

/-- čl. 164 st. 2 sentence 2: "Kad je u pitanju sticanje ili gubljenje prava, a postoji
vjerovatnoća da su se te činjenice i okolnosti naknadno izmijenile, ili ih na osnovu posebnih
propisa treba posebno dokazati, službena osoba će tražiti da stranka podnese posebne dokaze o tim
činjenicama i okolnostima, ili će ih organ sam pribaviti."

Conditions encoded: a fact of sentence 1 ('te činjenice': established by an authority or attested
in a public document), the acquisition or loss of a right, and either a likely change or a special
regulation requiring special proof. Compliant: special evidence from the party (a certificate or
other evidence) or obtained by the authority; not taking the fact as proved. -/
def changedFacts : Norm Fact Step :=
  { source := source "čl. 164 st. 2"
    scope := fun s => s.attested = true ∧ s.acquisitionOrLoss = true ∧
      (s.likelyChanged = true ∨ s.specialProofRequired = true)
    deontic := .duty fun _ c => c ≠ .takeAsProved }

/-- čl. 158 st. 4: "Prilikom rješavanja u upravnom postupku ne smije se od stranaka zahtijevati da
pribavljaju uvjerenja i druge javne isprave o činjenicama o kojima organi uprave i institucije iz
člana (1) stav (3) ovog zakona vode službene evidencije. Podaci o tim činjenicama pribavljaju se po
službenoj dužnosti."

Conditions encoded: deciding in an administrative procedure (every `Fact` is one) and a fact the
bodies of čl. 1 st. 3 keep official records of. Compliant: the data are obtained ex officio
(sentence 2), which also excludes requiring a certificate from the party (sentence 1). -/
def officialRecords : Norm Fact Step :=
  { source := source "čl. 158 st. 4"
    scope := fun s => s.inOfficialRecords = true
    deontic := .duty fun _ c => c = .exOfficio }

/-- The norms never collide: in every situation, obtaining the data ex officio honours both,
because čl. 164 st. 2 itself offers it ('ili će ih organ sam pribaviti'). -/
theorem no_collision (s : Fact) : ¬ Collide changedFacts officialRecords s :=
  fun ⟨_, _, h⟩ => h .exOfficio ⟨fun e => Step.noConfusion e, rfl⟩

/-- So no situation is a genuine conflict between them: the rejection of BIH-0005, proved. -/
theorem not_genuine : ∀ s, ¬ GenuineConflictAt changedFacts officialRecords s :=
  fun s h => no_collision s h.1

/-- Both norms do govern one situation (the theorem above is not vacuous): a decision on
acquiring a right, a fact attested by an older register extract, likely changed, and kept in an
official register. -/
theorem both_apply :
    changedFacts.applies ⟨true, true, true, false, true⟩ ∧
      officialRecords.applies ⟨true, true, true, false, true⟩ :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, .inl rfl⟩, Norm.applies_of_no_exceptions rfl rfl⟩

end BihLaw.Findings.Bih0005
