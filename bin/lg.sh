#!/bin/bash
echo "========== hadoop102 =========="

RUN_LOG="/opt/module/applog/run.log"
ERROR_LOG="/opt/module/applog/error.log"

ssh hadoop102 "cd /opt/module/applog; nohup java -jar gmall-remake-mock-2023-05-15-3.jar $1 $2 $3 >${RUN_LOG} 2>${ERROR_LOG} &"
echo "Application started. Check logs in ${RUN_LOG} and ${ERROR_LOG}"