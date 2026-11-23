/**
 * @description
 * Data transfer object (wrapper) used to shuttle aggregated Jira worklog
 * data — broken down by user story (Jira issue) for a single resource —
 * from JiraService/TimeTrackerController to the Time Tracker Lightning Web
 * Component's drill-down screen (PUL-16, opened by clicking a resource
 * name on the "Timelog - By Resource" grid). All fields are @AuraEnabled
 * so they can be consumed directly by LWC/Aura client-side code.
 *
 * Deliberately reuses TimeTrackerResponse.DateHeader for the date column
 * headers rather than redefining an equivalent class, since the date-axis
 * shape (label/dayName/month/isWeekend) is identical between the
 * by-resource (PUL-15) and by-user-story (PUL-16) grids.
 */
public with sharing class UserStoryTimeTrackerResponse {

    // Display name of the resource this drill-down is scoped to.
    @AuraEnabled
    public String resourceName;

    // Ordered list of every date in the requested range, used by the UI to
    // render the date column headers (including weekend flagging).
    @AuraEnabled
    public List<TimeTrackerResponse.DateHeader> headers =
        new List<TimeTrackerResponse.DateHeader>();

    // One entry per user story (Jira issue) this resource has logged time
    // against, with hours broken down by date, sorted by issue key.
    @AuraEnabled
    public List<IssueWrapper> issues = new List<IssueWrapper>();

    // Total hours logged (by this resource, across all their user stories)
    // for each date in the range, keyed by date string (YYYY-MM-DD). Used
    // for column-footer totals.
    @AuraEnabled
    public Map<String, Decimal> dateTotals = new Map<String, Decimal>();

    // Sum of all hours logged by this resource across every user story and
    // the entire date range.
    @AuraEnabled
    public Decimal grandTotal = 0;

    /**
     * @description
     * Represents a single user story (Jira issue) row in the PUL-16 grid,
     * including the issue's summary (shown on hover per the PUL-16
     * requirements), total logged hours, and a per-date breakdown of hours
     * logged by the scoped resource against that issue.
     */
    public class IssueWrapper {

        // Jira issue key (e.g. "PROJ-123"), shown as the row label.
        @AuraEnabled
        public String issueKey;

        // Issue summary/title, shown on hover over the issue key per the
        // PUL-16 requirements.
        @AuraEnabled
        public String issueSummary;

        // Sum of all hours the scoped resource logged against this issue
        // across the entire date range — feeds the bottom "total for that
        // row" cell called for in PUL-16.
        @AuraEnabled
        public Decimal totalHours = 0;

        // Hours the scoped resource logged against this issue for each
        // date in the range, keyed by date string (YYYY-MM-DD). Every date
        // header in the range is guaranteed to have an entry (defaulting
        // to 0) once fully built.
        @AuraEnabled
        public Map<String, Decimal> hoursByDate =
            new Map<String, Decimal>();

    }

}