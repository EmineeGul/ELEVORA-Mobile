package com.elevora.mobile.dto.request;

public record CrmReview(CrmFieldQuery scope, long event, long reference, long submission, long version,
                        String hash, long reviewer, String reviewerName, Boolean approved, String note) {}
