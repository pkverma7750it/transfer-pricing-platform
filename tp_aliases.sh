# Add to your ~/.bashrc or source this file

alias tp-status='docker-compose -f docker-compose.working.yml ps'
alias tp-logs='docker-compose -f docker-compose.working.yml logs -f'
alias tp-restart='docker-compose -f docker-compose.working.yml restart'
alias tp-stop='docker-compose -f docker-compose.working.yml down'
alias tp-start='docker-compose -f docker-compose.working.yml up -d'
alias tp-test='./advanced_test.sh'
alias tp-dashboard='./tp_dashboard.sh'
alias tp-monitor='./performance_monitor.sh'

echo "TP Platform aliases loaded!"
echo "  tp-status   - Check service status"
echo "  tp-logs     - View all logs"
echo "  tp-restart  - Restart services"
echo "  tp-test     - Run advanced tests"
echo "  tp-dashboard- Interactive dashboard"
