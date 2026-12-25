-- CureBalance settings. 1.0 = unchanged, 0.75 = 25 % less, 1.5 = 50 % more. Restart the game after a change.
return {
    LevelCost = 0.75,             -- price of each hospital level

    -- Employees
    EmployeeInventorySize = 1.5,  -- how much they can carry (rounded to whole items)
    EmployeeDailyWage = 1.0,
    EmployeeHiringCost = 1.0,
    EmployeeMovementSpeed = 1.0,
    EmployeePauseLength = 1.0,

    -- Hospital level at which an employee can be hired. Employees not listed keep the game's level.
    -- Custodians: Stan 3, Linda 7, Roger 13.  Guards: barnie 4, John 8, rhonda 12.
    -- Assistants: edna 5, andrea 9, julius 11.  Nurses: Kelly 6, victor 10, Martha 14.
    EmployeeUnlockLevel = {
        Kelly = 1,
    },
}
