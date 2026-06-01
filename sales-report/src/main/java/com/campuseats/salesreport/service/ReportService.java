package com.campuseats.salesreport.service;

import com.campuseats.salesreport.dao.ReportDAO;
import com.campuseats.salesreport.dto.RegistrationTrend;
import com.campuseats.salesreport.dto.ReportFilter;
import com.campuseats.salesreport.dto.StallRevenue;
import com.campuseats.salesreport.dto.TopItem;
import org.springframework.stereotype.Service;

import java.util.List;

@Service
public class ReportService {

    private final ReportDAO dao;

    public ReportService(ReportDAO dao) {
        this.dao = dao;
    }

    public List<StallRevenue> getDailyRevenue(ReportFilter filter) {
        return dao.getDailyRevenuePerStall(filter.getStartDate(), filter.getEndDate());
    }

    public List<TopItem> getTopItems(ReportFilter filter) {
        return dao.getTopItems(filter.getStartDate(), filter.getEndDate());
    }

    public List<RegistrationTrend> getRegistrationTrend(ReportFilter filter) {
        return dao.getRegistrationTrend(filter.getStartDate(), filter.getEndDate());
    }
}
