package tab

import (
	"chain"
	"testing"

	"gno.land/p/nt/avl/v0"
	"gno.land/p/nt/testutils/v0"
	"gno.land/p/nt/uassert/v0"
)

func resetTestState() {
	bounties = avl.Tree{}
	counter = 0
}

// TestPostClaimConfirm covers the happy path: post (with escrow) -> claim
// (worker) -> confirm (poster) -> escrow released, status completed.
// The actual coin movement is also proven by the live gnokey flow test
// (see BUILD-20261129.md); this test pins the status transitions.
func TestPostClaimConfirm(cur realm, t *testing.T) {
	defer resetTestState()

	pkgAddr := chain.PackageAddress("gno.land/r/tavern/tab")
	poster := testutils.TestAddress("poster1")
	worker := testutils.TestAddress("worker1")
	amount := chain.Coins{{Denom: "ugnot", Amount: 1000000}}
	testing.IssueCoins(pkgAddr, chain.Coins{{"ugnot", 100000000}})

	// Post (poster, with 1 GNOT escrow).
	testing.SetRealm(testing.NewUserRealm(poster))
	testing.SetOriginSend(amount)
	id := PostBounty(cross(cur), "Fix the tavern sign", "Repaint the wooden sign", 24)
	uassert.Equal(t, 1, id)
	uassert.Equal(t, 1, BountyCount())
	b := mustGet(1)
	uassert.True(t, b.status == StatusOpen, "expected status open")
	uassert.Equal(t, poster, b.poster)
	uassert.Equal(t, "1000000ugnot", b.amountStr)

	// Claim (worker).
	testing.SetRealm(testing.NewUserRealm(worker))
	ClaimBounty(cross(cur), 1)
	uassert.True(t, b.status == StatusClaimed, "expected status claimed")
	uassert.Equal(t, worker, b.worker)

	// Confirm (poster) — escrow releases to the worker.
	testing.SetRealm(testing.NewUserRealm(poster))
	ConfirmCompletion(cross(cur), 1)
	uassert.True(t, b.status == StatusCompleted, "expected status completed")
}

// TestNonPosterCannotConfirm: only the poster may confirm completion.
func TestNonPosterCannotConfirm(cur realm, t *testing.T) {
	defer resetTestState()

	pkgAddr := chain.PackageAddress("gno.land/r/tavern/tab")
	poster := testutils.TestAddress("poster1")
	worker := testutils.TestAddress("worker1")
	amount := chain.Coins{{Denom: "ugnot", Amount: 1000000}}
	testing.IssueCoins(pkgAddr, chain.Coins{{"ugnot", 100000000}})

	testing.SetRealm(testing.NewUserRealm(poster))
	testing.SetOriginSend(amount)
	PostBounty(cross(cur), "Polish the mugs", "Polish all 20 mugs", 24)

	testing.SetRealm(testing.NewUserRealm(worker))
	ClaimBounty(cross(cur), 1)

	// The worker (not the poster) tries to confirm — must abort.
	uassert.AbortsWithMessage(t, cur, "only the poster can confirm", func() {
		ConfirmCompletion(cross(cur), 1)
	})
}

// TestPosterCannotClaimOwn: the poster may not claim their own bounty.
func TestPosterCannotClaimOwn(cur realm, t *testing.T) {
	defer resetTestState()

	pkgAddr := chain.PackageAddress("gno.land/r/tavern/tab")
	poster := testutils.TestAddress("poster1")
	amount := chain.Coins{{Denom: "ugnot", Amount: 500000}}
	testing.IssueCoins(pkgAddr, chain.Coins{{"ugnot", 100000000}})

	testing.SetRealm(testing.NewUserRealm(poster))
	testing.SetOriginSend(amount)
	PostBounty(cross(cur), "Sweep the floor", "Sweep and mop the hall", 24)

	uassert.AbortsWithMessage(t, cur, "poster cannot claim their own bounty", func() {
		ClaimBounty(cross(cur), 1)
	})
}

// TestCancelReturnsEscrow: the poster may cancel while Open; the bounty
// becomes Cancelled (the coin refund is proven by the live flow test).
func TestCancelReturnsEscrow(cur realm, t *testing.T) {
	defer resetTestState()

	pkgAddr := chain.PackageAddress("gno.land/r/tavern/tab")
	poster := testutils.TestAddress("poster1")
	amount := chain.Coins{{Denom: "ugnot", Amount: 500000}}
	testing.IssueCoins(pkgAddr, chain.Coins{{"ugnot", 100000000}})

	testing.SetRealm(testing.NewUserRealm(poster))
	testing.SetOriginSend(amount)
	PostBounty(cross(cur), "Sweep the floor", "Sweep and mop the hall", 24)

	CancelBounty(cross(cur), 1)
	b := mustGet(1)
	uassert.True(t, b.status == StatusCancelled, "expected status cancelled")
}
