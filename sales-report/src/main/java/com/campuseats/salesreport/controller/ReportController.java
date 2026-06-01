package com.campuseats.salesreport.controller;

import com.campuseats.salesreport.dto.ReportFilter;
import com.campuseats.salesreport.service.ReportService;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.ModelAttribute;
import org.springframework.web.bind.annotation.PostMapping;

@Controller
public class ReportController {

    private final ReportService reportService;

    public ReportController(ReportService reportService) {
        this.reportService = reportService;
    }

    @GetMapping("/report")
    public String reportPage(@ModelAttribute("filter") ReportFilter filter, Model model) {
        loadReportData(filter, model);
        return "report";
    }

    @PostMapping("/report")
    public String applyFilter(@ModelAttribute("filter") ReportFilter filter, Model model) {
        loadReportData(filter, model);
        return "report";
    }

    private void loadReportData(ReportFilter filter, Model model) {
        model.addAttribute("dailyRevenue",       reportService.getDailyRevenue(filter));
        model.addAttribute("topItems",           reportService.getTopItems(filter));
        model.addAttribute("registrationTrend",  reportService.getRegistrationTrend(filter));
    }
}
