Config = Config or {}

-- These settings will apply to any NEW account that you create.
-- If you want to change the settings for an existing account, you will need to do so through the UI.
Config.DefaultAccountSettings = {
    hideBalance = false,
}

-- Limit the number of accounts that can be created by a single player.
Config.LimitAccountCreation = 5

-- Savings Account Configuration
Config.Savings = {
    Enabled = true,

    -- Duration options (in days) that admins configure
    DurationOptions = {
        { days = 7,   label = "1 Week" },
        { days = 30,  label = "1 Month" },
        { days = 90,  label = "3 Months" },
        { days = 180, label = "6 Months" }
    },

    -- Interest rates based on duration tiers
    InterestRates = {
        { minDays = 1,  maxDays = 7,   rate = 0.03 }, -- 3% annual rate for 7 days
        { minDays = 8,  maxDays = 30,  rate = 0.05 }, -- 5% annual rate for 30 days
        { minDays = 31, maxDays = 90,  rate = 0.10 }, -- 10% annual rate for 90 days
        { minDays = 91, maxDays = 180, rate = 0.15 }, -- 15% annual rate for 180 days
    },

    -- Minimum hold period before reduced penalty applies (in days)
    MinimumHoldPeriod = 7, -- Before 7 days = 100% interest loss, after 7 days = 50% penalty(configured below - EarlyWithdrawalPenalty)

    -- Early withdrawal penalty (percentage of earned interest lost)
    EarlyWithdrawalPenalty = 0.50, -- 50% penalty after minimum hold period (configured above - MinimumHoldPeriod)

    -- Minimum deposit amount when creating a savings account
    MinDeposit = 1000,

    -- Maximum number of savings accounts per player
    MaxSavingsAccounts = 3,

    -- Cron expression for interest calculation (daily at noon)
    InterestCronExpression = "0 12 * * *",

}

-- Transaction and balance limits (all optional)
Config.Limits = {
    Enabled = false,

    Deposit = {
        -- Maximum allowed deposit amount per transaction.
        -- Set to nil to disable this check.
        MaxAmountPerTransaction = nil,
    },

    Withdraw = {
        -- Maximum allowed withdrawal amount per transaction.
        -- Set to nil to disable this check.
        MaxAmountPerTransaction = nil,
    },

    Transfer = {
        -- Maximum allowed transfer amount per transaction.
        -- Set to nil to disable this check.
        MaxAmountPerTransaction = nil,
    },

    -- Maximum balance per account type after incoming funds are applied.
    -- Set individual keys to nil to disable the check for that account type.
    AccountMaxBalanceByType = {
        personal = nil,
        shared = nil,
        business = nil,
        savings = nil,
    },

    -- Maximum total balance for a single owner across all owned accounts.
    -- Uses ownerId and includes accounts where the player is the owner.
    -- Set to nil to disable this check.
    --
    -- Covers:
    --   - Personal account (bank balance from framework)
    --   - Shared accounts they own
    --   - Savings accounts they own
    -- Does NOT include society/job-owned accounts (including society business accounts),
    -- because those use the society name as ownerId, not the character identifier.
    --
    -- Example: OwnerMaxTotalBalance = 150000. Character owns:
    --   - Personal: $80,000
    --   - Shared "House Fund": $30,000
    --   - Shared "Car Fund": $50,000
    --   Total = $160,000 → deposit/transfer blocked until total ≤ $150,000.
    OwnerMaxTotalBalance = nil,
}
