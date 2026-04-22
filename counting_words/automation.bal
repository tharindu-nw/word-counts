import ballerina/task;
import ballerina/log;

task:JobId? activeJobId = ();

class WordFetchJob {
    *task:Job;

    public function execute() {
        error? execResult = fetchAndWriteWord();
        if execResult is error {
            log:printError("Error fetching/writing word", execResult);
        }
    }
}

function startScheduler() returns error? {
    task:JobId? currentJobId = activeJobId;
    if currentJobId != () {
        return error("Scheduler is already running");
    }
    task:JobId newJobId = check task:scheduleJobRecurByFrequency(new WordFetchJob(), 2);
    activeJobId = newJobId;
    log:printInfo("Scheduler started");
}

function stopScheduler() returns error? {
    task:JobId? currentJobId = activeJobId;
    if currentJobId is () {
        return error("Scheduler is not running");
    }
    check task:unscheduleJob(currentJobId);
    activeJobId = ();
    log:printInfo("Scheduler stopped");
}
