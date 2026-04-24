'use client';

import { useState, useEffect } from 'react';
import { 
  ChartBarIcon, 
  ExclamationTriangleIcon, 
  DocumentTextIcon,
  BuildingOfficeIcon 
} from '@heroicons/react/24/outline';
import { LineChart, Line, BarChart, Bar, XAxis, YAxis, CartesianGrid, Tooltip, Legend, ResponsiveContainer } from 'recharts';

interface RiskMetric {
  totalEntities: number;
  highRiskCount: number;
  averageRiskScore: number;
  pendingAnalysis: number;
}

export default function Dashboard() {
  const [metrics, setMetrics] = useState<RiskMetric>({
    totalEntities: 0,
    highRiskCount: 0,
    averageRiskScore: 0,
    pendingAnalysis: 0
  });
  
  const [trendData, setTrendData] = useState([]);

  useEffect(() => {
    // Fetch dashboard data
    fetchDashboardData();
  }, []);

  const fetchDashboardData = async () => {
    try {
      // In production, fetch from actual API
      setMetrics({
        totalEntities: 156,
        highRiskCount: 23,
        averageRiskScore: 342,
        pendingAnalysis: 12
      });
      
      setTrendData([
        { month: 'Jan', risk: 320, margin: 8.5 },
        { month: 'Feb', risk: 345, margin: 8.2 },
        { month: 'Mar', risk: 338, margin: 8.4 },
        { month: 'Apr', risk: 356, margin: 8.1 },
        { month: 'May', risk: 342, margin: 8.3 },
        { month: 'Jun', risk: 350, margin: 8.0 },
      ]);
    } catch (error) {
      console.error('Error fetching dashboard data:', error);
    }
  };

  const stats = [
    { name: 'Total Entities', value: metrics.totalEntities, icon: BuildingOfficeIcon, color: 'bg-blue-500' },
    { name: 'High Risk Entities', value: metrics.highRiskCount, icon: ExclamationTriangleIcon, color: 'bg-red-500' },
    { name: 'Avg Risk Score', value: metrics.averageRiskScore, icon: ChartBarIcon, color: 'bg-yellow-500' },
    { name: 'Pending Analysis', value: metrics.pendingAnalysis, icon: DocumentTextIcon, color: 'bg-green-500' },
  ];

  return (
    <div className="py-8">
      <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
        <h1 className="text-2xl font-semibold text-gray-900 mb-8">Dashboard</h1>
        
        {/* Stats Grid */}
        <div className="grid grid-cols-1 gap-5 sm:grid-cols-2 lg:grid-cols-4 mb-8">
          {stats.map((stat) => (
            <div key={stat.name} className="card">
              <div className="flex items-center">
                <div className={`${stat.color} p-3 rounded-lg`}>
                  <stat.icon className="h-6 w-6 text-white" />
                </div>
                <div className="ml-4">
                  <p className="text-sm font-medium text-gray-600">{stat.name}</p>
                  <p className="text-2xl font-semibold text-gray-900">{stat.value}</p>
                </div>
              </div>
            </div>
          ))}
        </div>
        
        {/* Charts */}
        <div className="grid grid-cols-1 lg:grid-cols-2 gap-8">
          <div className="card">
            <h2 className="text-lg font-medium text-gray-900 mb-4">Risk Trend</h2>
            <ResponsiveContainer width="100%" height={300}>
              <LineChart data={trendData}>
                <CartesianGrid strokeDasharray="3 3" />
                <XAxis dataKey="month" />
                <YAxis />
                <Tooltip />
                <Legend />
                <Line type="monotone" dataKey="risk" stroke="#ef4444" name="Risk Score" />
              </LineChart>
            </ResponsiveContainer>
          </div>
          
          <div className="card">
            <h2 className="text-lg font-medium text-gray-900 mb-4">Margin Analysis</h2>
            <ResponsiveContainer width="100%" height={300}>
              <BarChart data={trendData}>
                <CartesianGrid strokeDasharray="3 3" />
                <XAxis dataKey="month" />
                <YAxis />
                <Tooltip />
                <Legend />
                <Bar dataKey="margin" fill="#3b82f6" name="Operating Margin %" />
              </BarChart>
            </ResponsiveContainer>
          </div>
        </div>
        
        {/* Recent Activity */}
        <div className="mt-8 card">
          <h2 className="text-lg font-medium text-gray-900 mb-4">Recent Analyses</h2>
          <div className="overflow-x-auto">
            <table className="min-w-full divide-y divide-gray-200">
              <thead>
                <tr>
                  <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Entity</th>
                  <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Date</th>
                  <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Risk Score</th>
                  <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Status</th>
                </tr>
              </thead>
              <tbody className="bg-white divide-y divide-gray-200">
                {[
                  { entity: "ABC Manufacturing", date: "2024-01-15", score: 245, status: "LOW" },
                  { entity: "XYZ Tech Solutions", date: "2024-01-14", score: 678, status: "HIGH" },
                  { entity: "Global Services Inc", date: "2024-01-13", score: 423, status: "MEDIUM" },
                ].map((item, idx) => (
                  <tr key={idx}>
                    <td className="px-6 py-4 whitespace-nowrap text-sm text-gray-900">{item.entity}</td>
                    <td className="px-6 py-4 whitespace-nowrap text-sm text-gray-500">{item.date}</td>
                    <td className="px-6 py-4 whitespace-nowrap text-sm text-gray-900">{item.score}</td>
                    <td className="px-6 py-4 whitespace-nowrap">
                      <span className={`px-2 inline-flex text-xs leading-5 font-semibold rounded-full 
                        ${item.status === 'LOW' ? 'bg-green-100 text-green-800' : 
                          item.status === 'HIGH' ? 'bg-red-100 text-red-800' : 
                          'bg-yellow-100 text-yellow-800'}`}>
                        {item.status}
                      </span>
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        </div>
      </div>
    </div>
  );
}
